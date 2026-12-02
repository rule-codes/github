#if HTTPClient
    import Byte
    public import GitHub_Organizations
    public import HTTP
    public import HTTP_Client
    import JSON
    import RFC_3986
    import RFC_8288
    import RFC_9110
    import Tagged

    extension GitHub.Organization.Repositories.Client {
        public init(http: HTTP.Client, token: String) {
            self.init {
                (
                    request: GitHub.Organization.Repositories.Request
                ) async throws(Either<
                    Async.Lifecycle.Error, GitHub.Organization.Repositories.Page.Error
                >) -> GitHub.Organization.Repositories.Page in
                let message: IETF.RFC.`9110`.Message.Request<[Byte]>
                do throws(GitHub.Organization.Repositories.Page.Error) {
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

                do throws(GitHub.Organization.Repositories.Page.Error) {
                    return try Self.page(response, after: request)
                } catch {
                    throw .right(error)
                }
            }
        }
    }

    extension GitHub.Organization.Repositories.Client {
        static func message(
            _ request: GitHub.Organization.Repositories.Request,
            token: String
        ) throws(GitHub.Organization.Repositories.Page.Error) -> IETF.RFC.`9110`.Message.Request<[Byte]> {
            let organization = request.organization.underlying
            let login = organization.utf8.allSatisfy { byte in
                (byte >= 0x30 && byte <= 0x39) || ((byte | 0x20) >= 0x61 && (byte | 0x20) <= 0x7A) || byte == 0x2D
            }
            guard !organization.isEmpty, login else { throw .transport }

            let address =
                "https://api.github.com/orgs/\(organization)/repos"
                + "?type=\(request.type)"
                + "&per_page=\(request.size)"
                + "&page=\(request.page)"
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
    }

    extension GitHub.Organization.Repositories.Client {
        static func page(
            _ response: IETF.RFC.`9110`.Message.Response<[Byte]>,
            after request: GitHub.Organization.Repositories.Request
        ) throws(GitHub.Organization.Repositories.Page.Error) -> GitHub.Organization.Repositories.Page {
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
        ) throws(GitHub.Organization.Repositories.Page.Error) -> [GitHub.Repository.Summary] {
            guard let content else { throw .malformedResponse }
            let json: JSON
            do throws(JSON.Error) {
                json = try JSON.parse(content)
            } catch {
                throw .malformedResponse
            }
            guard let elements = json.array else { throw .malformedResponse }

            var repositories: [GitHub.Repository.Summary] = []
            repositories.reserveCapacity(elements.count)
            for element in elements {
                repositories.append(try Self.summary(element))
            }
            return repositories
        }

        static func summary(
            _ json: JSON
        ) throws(GitHub.Organization.Repositories.Page.Error) -> GitHub.Repository.Summary {
            guard
                let id = Int64(json["id"]).flatMap(UInt64.init(exactly:)),
                json["name"].isString,
                let archived = Bool(json["archived"]),
                let disabled = Bool(json["disabled"]),
                let fork = Bool(json["fork"]),
                let visibility = GitHub.Repository.Visibility(rawValue: String(json["visibility"]))
            else {
                throw .malformedResponse
            }
            return .init(
                id: GitHub.Repository.ID(id),
                name: GitHub.Repository.Name(String(json["name"])),
                archived: archived,
                disabled: disabled,
                fork: fork,
                visibility: visibility
            )
        }

        static func next(
            _ headers: IETF.RFC.`9110`.Message.Headers,
            after request: GitHub.Organization.Repositories.Request
        ) throws(GitHub.Organization.Repositories.Page.Error) -> GitHub.Organization.Repositories.Request? {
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

            return .init(organization: request.organization, type: request.type, page: page, size: size)
        }
    }
#endif
