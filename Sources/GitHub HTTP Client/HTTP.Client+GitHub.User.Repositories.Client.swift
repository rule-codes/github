#if HTTPClient
    import Byte
    public import GitHub_Users
    public import HTTP
    public import HTTP_Client
    import JSON
    import RFC_3339
    import RFC_3986
    import RFC_8288
    import RFC_9110
    import Tagged

    extension GitHub.User.Repositories.Client {
        public init(http: HTTP.Client, token: String) {
            self.init {
                (
                    request: GitHub.User.Repositories.Request
                ) async throws(Either<
                    Async.Lifecycle.Error, GitHub.User.Repositories.Page.Error
                >) -> GitHub.User.Repositories.Page in
                let message: IETF.RFC.`9110`.Message.Request<[Byte]>
                do throws(GitHub.User.Repositories.Page.Error) {
                    message = try Self.message(request, token: token)
                } catch {
                    throw .right(error)
                }

                let response: IETF.RFC.`9110`.Message.Response<[Byte]>
                do throws(HTTP.Client.Error) {
                    response = try await http.send(message)
                } catch {
                    guard !Task<Never, Never>.isCancelled else { throw .left(.cancelled) }
                    throw .right(.transport)
                }

                do throws(GitHub.User.Repositories.Page.Error) {
                    return try Self.page(response, after: request)
                } catch {
                    throw .right(error)
                }
            }
        }
    }

    extension GitHub.User.Repositories.Client {
        static func message(
            _ request: GitHub.User.Repositories.Request,
            token: String
        ) throws(GitHub.User.Repositories.Page.Error) -> IETF.RFC.`9110`.Message.Request<[Byte]> {
            var parameters: [String] = []
            if let visibility = request.visibility { parameters.append("visibility=\(visibility.rawValue)") }
            if let affiliation = request.affiliation {
                let valid = affiliation.utf8.allSatisfy { byte in
                    (byte >= 0x61 && byte <= 0x7A) || byte == 0x5F || byte == 0x2C
                }
                guard !affiliation.isEmpty, valid else { throw .transport }
                parameters.append("affiliation=\(affiliation)")
            }
            if let type = request.type { parameters.append("type=\(type.rawValue)") }
            if let sort = request.sort { parameters.append("sort=\(sort.rawValue)") }
            if let direction = request.direction { parameters.append("direction=\(direction.rawValue)") }
            if let size = request.size { parameters.append("per_page=\(size)") }
            if let page = request.page { parameters.append("page=\(page)") }
            if let since = request.since { parameters.append("since=\(Self.query(since))") }
            if let before = request.before { parameters.append("before=\(Self.query(before))") }

            var address = "https://api.github.com/user/repos"
            if !parameters.isEmpty { address += "?" + parameters.joined(separator: "&") }
            let resource: IETF.RFC.`3986`.URI
            do throws(IETF.RFC.`3986`.Error) {
                resource = try IETF.RFC.`3986`.URI(address)
            } catch {
                throw .transport
            }

            var headers = IETF.RFC.`9110`.Message.Headers()
            do throws(IETF.RFC.`9110`.Field.Error) {
                headers.append(try .init(name: "Accept", value: "application/vnd.github+json"))
                headers.append(try .init(name: "Authorization", value: "Bearer \(token)"))
                headers.append(try .init(name: "User-Agent", value: "swift-github"))
                headers.append(try .init(name: "X-GitHub-Api-Version", value: "2022-11-28"))
            } catch {
                throw .transport
            }

            return .init(method: .get, target: .resource(resource), headers: headers)
        }

        /// The timestamp as a query value: a `+` in its offset is percent-encoded, so it is not read as a space.
        static func query(_ time: IETF.RFC.`3339`.DateTime) -> String {
            time.rawValue.replacing("+", with: "%2B")
        }
    }

    extension GitHub.User.Repositories.Client {
        static func page(
            _ response: IETF.RFC.`9110`.Message.Response<[Byte]>,
            after request: GitHub.User.Repositories.Request
        ) throws(GitHub.User.Repositories.Page.Error) -> GitHub.User.Repositories.Page {
            guard response.status.isSuccessful else {
                switch response.status.code {
                case 401: throw .authentication
                case 403: throw .forbidden
                default: throw .rejected
                }
            }
            return .init(
                response: .init(repositories: try Self.repositories(response.content)),
                next: try Self.next(response.headers, after: request)
            )
        }

        static func repositories(
            _ content: [Byte]?
        ) throws(GitHub.User.Repositories.Page.Error) -> [GitHub.Repository.Metadata] {
            guard let content else { throw .malformedResponse }
            let json: JSON
            do throws(JSON.Error) {
                json = try JSON.parse(content)
            } catch {
                throw .malformedResponse
            }
            guard let elements = json.array else { throw .malformedResponse }

            var repositories: [GitHub.Repository.Metadata] = []
            repositories.reserveCapacity(elements.count)
            for element in elements {
                repositories.append(try Self.metadata(element))
            }
            return repositories
        }

        static func metadata(
            _ json: JSON
        ) throws(GitHub.User.Repositories.Page.Error) -> GitHub.Repository.Metadata {
            guard
                let id = Self.count(json["id"]),
                let visibility = GitHub.Repository.Visibility(rawValue: String(json["visibility"])),
                let topics = json["topics"].array,
                let stargazers = Self.count(json["stargazers_count"]),
                let forks = Self.count(json["forks_count"]),
                let issues = Self.count(json["open_issues_count"]),
                let watchers = Self.count(json["watchers_count"]),
                let size = Self.count(json["size"])
            else {
                throw .malformedResponse
            }

            var names: [String] = []
            for topic in topics {
                names.append(try Self.text(topic))
            }

            return .init(
                id: .init(id),
                nodeID: try Self.text(json["node_id"]),
                name: .init(try Self.text(json["name"])),
                fullName: try Self.text(json["full_name"]),
                owner: try Self.owner(json["owner"]),
                htmlURL: try Self.uri(json["html_url"]),
                url: try Self.uri(json["url"]),
                homepage: try Self.homepage(json["homepage"]),
                description: try Self.optional(json["description"]),
                isPrivate: try Self.flag(json["private"]),
                isFork: try Self.flag(json["fork"]),
                isArchived: try Self.flag(json["archived"]),
                isDisabled: try Self.flag(json["disabled"]),
                isTemplate: try Self.flag(json["is_template"]),
                hasIssues: try Self.flag(json["has_issues"]),
                hasProjects: try Self.flag(json["has_projects"]),
                hasDownloads: try Self.flag(json["has_downloads"]),
                hasWiki: try Self.flag(json["has_wiki"]),
                hasPages: try Self.flag(json["has_pages"]),
                allowForking: try Self.flag(json["allow_forking"]),
                language: try Self.optional(json["language"]),
                visibility: visibility,
                defaultBranch: try Self.text(json["default_branch"]),
                topics: names,
                license: try Self.license(json["license"]),
                stargazersCount: stargazers,
                forksCount: forks,
                openIssuesCount: issues,
                watchersCount: watchers,
                size: size,
                createdAt: try Self.time(json["created_at"]),
                updatedAt: try Self.time(json["updated_at"]),
                pushedAt: json["pushed_at"].isNull ? nil : try Self.time(json["pushed_at"])
            )
        }

        static func owner(_ json: JSON) throws(GitHub.User.Repositories.Page.Error) -> GitHub.Owner.Summary {
            guard
                let id = Self.count(json["id"]),
                let siteAdmin = Bool(json["site_admin"])
            else {
                throw .malformedResponse
            }
            return .init(
                id: .init(id),
                login: .init(try Self.text(json["login"])),
                nodeID: try Self.text(json["node_id"]),
                avatarURL: try Self.uri(json["avatar_url"]),
                gravatarID: try Self.text(json["gravatar_id"]),
                url: try Self.uri(json["url"]),
                htmlURL: try Self.uri(json["html_url"]),
                type: try Self.text(json["type"]),
                siteAdmin: siteAdmin
            )
        }

        static func license(_ json: JSON) throws(GitHub.User.Repositories.Page.Error) -> GitHub.Repository.License? {
            guard !json.isNull else { return nil }
            return .init(
                key: try Self.text(json["key"]),
                name: try Self.text(json["name"]),
                spdxID: try Self.text(json["spdx_id"]),
                url: json["url"].isNull ? nil : try Self.uri(json["url"]),
                nodeID: try Self.text(json["node_id"])
            )
        }

        /// GitHub sends a repository without a homepage as `null` or as an empty string.
        static func homepage(_ json: JSON) throws(GitHub.User.Repositories.Page.Error) -> IETF.RFC.`3986`.URI? {
            guard let text = try Self.optional(json), !text.isEmpty else { return nil }
            return try Self.uri(json)
        }

        static func count(_ json: JSON) -> UInt64? {
            Int64(json).flatMap(UInt64.init(exactly:))
        }

        static func flag(_ json: JSON) throws(GitHub.User.Repositories.Page.Error) -> Bool {
            guard let value = Bool(json) else { throw .malformedResponse }
            return value
        }

        static func text(_ json: JSON) throws(GitHub.User.Repositories.Page.Error) -> String {
            guard json.isString else { throw .malformedResponse }
            return String(json)
        }

        static func optional(_ json: JSON) throws(GitHub.User.Repositories.Page.Error) -> String? {
            json.isNull ? nil : try Self.text(json)
        }

        static func uri(_ json: JSON) throws(GitHub.User.Repositories.Page.Error) -> IETF.RFC.`3986`.URI {
            let text = try Self.text(json)
            do throws(IETF.RFC.`3986`.Error) {
                return try IETF.RFC.`3986`.URI(text)
            } catch {
                throw .malformedResponse
            }
        }

        static func time(_ json: JSON) throws(GitHub.User.Repositories.Page.Error) -> IETF.RFC.`3339`.DateTime {
            let text = try Self.text(json)
            do throws(IETF.RFC.`3339`.DateTime.Error) {
                return try IETF.RFC.`3339`.DateTime(text)
            } catch {
                throw .malformedResponse
            }
        }

        static func next(
            _ headers: IETF.RFC.`9110`.Message.Headers,
            after request: GitHub.User.Repositories.Request
        ) throws(GitHub.User.Repositories.Page.Error) -> GitHub.User.Repositories.Request? {
            let links: [IETF.RFC.`8288`.Link]
            do throws(IETF.RFC.`8288`.Link.Parse.Error) {
                links = try IETF.RFC.`8288`.Link.Parse()(headers)
            } catch {
                throw .malformedResponse
            }
            guard let link = links.first(where: { $0.relations.contains(.next) }) else { return nil }

            guard
                let query = link.target.query,
                let number = query.first(for: "page").flatMap({ UInt($0) }),
                let page = GitHub.Page.Number(rawValue: number)
            else {
                throw .malformedResponse
            }

            var size = request.size
            if let value = query.first(for: "per_page") {
                guard let parsed = UInt(value).flatMap({ GitHub.Page.Size(rawValue: $0) }) else {
                    throw .malformedResponse
                }
                size = parsed
            }

            return .init(
                visibility: request.visibility,
                affiliation: request.affiliation,
                type: request.type,
                sort: request.sort,
                direction: request.direction,
                page: page,
                size: size,
                since: request.since,
                before: request.before
            )
        }
    }
#endif
