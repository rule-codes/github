#if HTTPClient
    import Byte
    public import GitHub
    public import HTTP
    public import HTTP_Client
    import IETF_RFC_9110
    import JSON
    import Tagged

    extension GitHub.Branch.Client {
        public init(http: HTTP.Client, token: String) {
            self.init(
                list: { (repository: GitHub.Repository.Slug) async throws(Failure) -> [GitHub.Branch.Summary] in
                    var branches: [GitHub.Branch.Summary] = []
                    for page in 1...Self.pages {
                        let response = try await Self.send(.get, in: repository, "/branches?per_page=\(Self.size)&page=\(page)", over: http, token: token)
                        let read = try Self.summaries(response.content)
                        branches += read
                        if read.count < Self.size { break }
                    }
                    return branches
                },
                head: { (request: GitHub.Branch.Reference) async throws(Failure) -> GitHub.Branch.Head in
                    guard let name = Self.path(request.name) else { throw .right(.transport) }
                    let response = try await Self.send(.get, in: request.repository, "/branches/\(name)", over: http, token: token)
                    return try Self.head(response.content)
                },
                compare: { (request: GitHub.Branch.Compare) async throws(Failure) -> GitHub.Branch.Comparison in
                    guard let base = Self.path(request.base), let head = Self.path(request.head) else { throw .right(.transport) }
                    let response = try await Self.send(.get, in: request.repository, "/compare/\(base)...\(head)?per_page=1", over: http, token: token)
                    return try Self.comparison(response.content)
                },
                delete: { (request: GitHub.Branch.Reference) async throws(Failure) in
                    guard let name = Self.path(request.name) else { throw .right(.transport) }
                    _ = try await Self.send(.delete, in: request.repository, "/git/refs/heads/\(name)", over: http, token: token)
                }
            )
        }
    }

    extension GitHub.Branch.Client {
        typealias Failure = Either<Async.Lifecycle.Error, GitHub.Branch.Error>

        static var pages: Int { 10 }

        static var size: Int { 100 }

        static func path(_ name: GitHub.Branch.Name) -> String? {
            let segments = name.underlying.split(separator: "/", omittingEmptySubsequences: false)
            guard
                !segments.isEmpty,
                segments.allSatisfy({ segment in
                    segment != "." && segment != ".."
                        && GitHub.Wire.segment(String(segment), extra: [0x2D, 0x2E, 0x5F])
                })
            else { return nil }
            return name.underlying
        }

        static func send(
            _ method: IETF.RFC.`9110`.Method,
            in repository: GitHub.Repository.Slug,
            _ path: String,
            over http: HTTP.Client,
            token: String
        ) async throws(Failure) -> IETF.RFC.`9110`.Message.Response<[Byte]> {
            guard
                let slug = GitHub.Wire.path(repository),
                let message = GitHub.Wire.message(method, "\(GitHub.Wire.origin)/repos/\(slug)\(path)", token: token)
            else { throw .right(.transport) }

            let response: IETF.RFC.`9110`.Message.Response<[Byte]>
            do throws(HTTP.Client.Error) {
                response = try await http.send(message)
            } catch {
                guard !Task<Never, Never>.isCancelled else { throw .left(.cancelled) }
                throw .right(.transport)
            }
            guard response.status.isSuccessful else {
                switch response.status.code {
                case 401: throw .right(.authentication)
                case 403: throw .right(.forbidden)
                case 404, 410: throw .right(.notFound)
                case 422: throw .right(.unprocessable)
                default: throw .right(.rejected)
                }
            }
            return response
        }

        static func json(_ content: [Byte]?) throws(Failure) -> JSON {
            guard let content else { throw .right(.malformedResponse) }
            do throws(JSON.Error) {
                return try JSON.parse(content)
            } catch {
                throw .right(.malformedResponse)
            }
        }

        static func summaries(_ content: [Byte]?) throws(Failure) -> [GitHub.Branch.Summary] {
            guard let elements = try Self.json(content).array else { throw .right(.malformedResponse) }
            var branches: [GitHub.Branch.Summary] = []
            for element in elements {
                guard element["name"].isString, element["commit"]["sha"].isString else { throw .right(.malformedResponse) }
                branches.append(
                    .init(
                        name: .init(String(element["name"])),
                        commit: String(element["commit"]["sha"]),
                        protected: Bool(element["protected"]) ?? false
                    )
                )
            }
            return branches
        }

        static func head(_ content: [Byte]?) throws(Failure) -> GitHub.Branch.Head {
            let json = try Self.json(content)
            guard json["name"].isString, json["commit"]["sha"].isString, json["commit"]["commit"]["tree"]["sha"].isString else {
                throw .right(.malformedResponse)
            }
            return .init(
                name: .init(String(json["name"])),
                commit: String(json["commit"]["sha"]),
                tree: String(json["commit"]["commit"]["tree"]["sha"])
            )
        }

        static func comparison(_ content: [Byte]?) throws(Failure) -> GitHub.Branch.Comparison {
            let json = try Self.json(content)
            guard let ahead = Int(json["ahead_by"]), let behind = Int(json["behind_by"]) else { throw .right(.malformedResponse) }
            return .init(ahead: ahead, behind: behind)
        }
    }
#endif
