#if HTTPClient
    import Byte
    public import GitHub
    public import HTTP
    public import HTTP_Client
    import JSON
    import IETF_RFC_3339
    import IETF_RFC_3986
    import IETF_RFC_8288
    import IETF_RFC_9110
    import Tagged

    extension GitHub.Workflow.Run.Jobs.Client {
        public init(http: HTTP.Client, token: String) {
            self.init {
                (
                    request: GitHub.Workflow.Run.Jobs
                ) async throws(Either<
                    Async.Lifecycle.Error, GitHub.Page.Error
                >) -> GitHub.Traversal.Page<GitHub.Workflow.Run.Jobs, GitHub.Workflow.Run.Job> in
                let message: IETF.RFC.`9110`.Message.Request<[Byte]>
                do throws(GitHub.Page.Error) {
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

                do throws(GitHub.Page.Error) {
                    return try Self.page(response, after: request)
                } catch {
                    throw .right(error)
                }
            }
        }
    }

    extension GitHub.Workflow.Run.Jobs.Client {
        static func message(
            _ request: GitHub.Workflow.Run.Jobs,
            token: String
        ) throws(GitHub.Page.Error) -> IETF.RFC.`9110`.Message.Request<[Byte]> {
            let owner = request.repository.owner.underlying
            let name = request.repository.name.underlying
            guard
                Self.segment(owner, extra: [0x2D]),
                Self.segment(name, extra: [0x2D, 0x2E, 0x5F]),
                name != ".", name != ".."
            else { throw .transport }

            let address =
                "https://api.github.com/repos/\(owner)/\(name)/actions/runs/\(request.run.underlying)/jobs"
                + "?per_page=\(request.size)"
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

        /// Whether `text` is one non-empty path segment of ASCII letters, digits and the bytes in `extra`.
        static func segment(_ text: String, extra: Set<UInt8>) -> Bool {
            !text.isEmpty
                && text.utf8.allSatisfy { byte in
                    (byte >= 0x30 && byte <= 0x39) || ((byte | 0x20) >= 0x61 && (byte | 0x20) <= 0x7A)
                        || extra.contains(byte)
                }
        }
    }

    extension GitHub.Workflow.Run.Jobs.Client {
        static func page(
            _ response: IETF.RFC.`9110`.Message.Response<[Byte]>,
            after request: GitHub.Workflow.Run.Jobs
        ) throws(GitHub.Page.Error) -> GitHub.Traversal.Page<GitHub.Workflow.Run.Jobs, GitHub.Workflow.Run.Job> {
            guard response.status.isSuccessful else {
                switch response.status.code {
                case 401: throw .authentication
                case 403: throw .forbidden
                default: throw .rejected
                }
            }
            return .init(
                elements: try Self.jobs(response.content),
                next: try Self.next(response.headers, after: request)
            )
        }

        /// The jobs of a page: `{"total_count": n, "jobs": [...]}`.
        static func jobs(_ content: [Byte]?) throws(GitHub.Page.Error) -> [GitHub.Workflow.Run.Job] {
            guard let content else { throw .malformedResponse }
            let json: JSON
            do throws(JSON.Error) {
                json = try JSON.parse(content)
            } catch {
                throw .malformedResponse
            }
            guard let elements = json["jobs"].array else { throw .malformedResponse }
            var jobs: [GitHub.Workflow.Run.Job] = []
            jobs.reserveCapacity(elements.count)
            for element in elements { jobs.append(try Self.job(element)) }
            return jobs
        }

        /// One job: its `name`, `created_at`, `started_at`, `completed_at`, `conclusion` and `runner_name`. A
        /// conclusion GitHub names and this package does not know is none.
        static func job(_ json: JSON) throws(GitHub.Page.Error) -> GitHub.Workflow.Run.Job {
            guard json["name"].isString else { throw .malformedResponse }
            return .init(
                name: String(json["name"]),
                queued: try Self.time(json["created_at"]),
                started: try Self.time(json["started_at"]),
                completed: try Self.time(json["completed_at"]),
                conclusion: json["conclusion"].isString ? .init(rawValue: String(json["conclusion"])) : nil,
                runner: json["runner_name"].isString ? String(json["runner_name"]) : nil
            )
        }

        /// A time in RFC 3339; none for null or an empty string.
        static func time(_ json: JSON) throws(GitHub.Page.Error) -> IETF.RFC.`3339`.DateTime? {
            guard json.isString, !String(json).isEmpty else { return nil }
            do throws(IETF.RFC.`3339`.DateTime.Error) {
                return try IETF.RFC.`3339`.DateTime(String(json))
            } catch {
                throw .malformedResponse
            }
        }

        static func next(
            _ headers: IETF.RFC.`9110`.Message.Headers,
            after request: GitHub.Workflow.Run.Jobs
        ) throws(GitHub.Page.Error) -> GitHub.Workflow.Run.Jobs? {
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
            return .init(repository: request.repository, run: request.run, page: page, size: request.size)
        }
    }
#endif
