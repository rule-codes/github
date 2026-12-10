#if HTTPClient
    import Byte
    public import GitHub
    public import HTTP
    public import HTTP_Client
    import IETF_RFC_9110
    import JSON
    import Tagged

    extension GitHub.Issue.Client {
        public init(http: HTTP.Client, token: String) {
            self.init(
                open: { (request: GitHub.Issue.Create) async throws(Failure) -> GitHub.Issue.Summary in
                    var members: [(String, JSON)] = [
                        ("title", .string(request.title)), ("body", .string(request.body)),
                    ]
                    if !request.labels.isEmpty {
                        members.append(("labels", .array(request.labels.map { JSON.string($0) })))
                    }
                    let response = try await Self.send(
                        .post,
                        in: request.repository,
                        "/issues",
                        members,
                        over: http,
                        token: token
                    )
                    do throws(GitHub.Issue.Error) {
                        return try Self.summary(response.content)
                    } catch {
                        throw .right(error)
                    }
                },
                comment: { (request: GitHub.Issue.Comment) async throws(Failure) in
                    _ = try await Self.send(
                        .post,
                        in: request.repository,
                        "/issues/\(request.number)/comments",
                        [("body", .string(request.body))],
                        over: http,
                        token: token
                    )
                },
                update: { (request: GitHub.Issue.Update) async throws(Failure) in
                    _ = try await Self.send(
                        .patch,
                        in: request.repository,
                        "/issues/\(request.number)",
                        [("state", .string(request.state.rawValue))],
                        over: http,
                        token: token
                    )
                }
            )
        }
    }

    extension GitHub.Issue.Client {
        typealias Failure = Either<Async.Lifecycle.Error, GitHub.Issue.Error>

        static func send(
            _ method: IETF.RFC.`9110`.Method,
            in repository: GitHub.Repository.Slug,
            _ path: String,
            _ members: [(String, JSON)],
            over http: HTTP.Client,
            token: String
        ) async throws(Failure) -> IETF.RFC.`9110`.Message.Response<[Byte]> {
            guard
                let slug = GitHub.Wire.path(repository),
                let message = GitHub.Wire.message(
                    method,
                    "\(GitHub.Wire.origin)/repos/\(slug)\(path)",
                    token: token,
                    content: JSON.object(members).serialize(as: [UInt8].self).map { Byte($0) }
                )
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

        static func summary(_ content: [Byte]?) throws(GitHub.Issue.Error) -> GitHub.Issue.Summary {
            guard let content else { throw .malformedResponse }
            let json: JSON
            do throws(JSON.Error) {
                json = try JSON.parse(content)
            } catch {
                throw .malformedResponse
            }
            guard
                let number = Int(json["number"]),
                json["node_id"].isString, json["title"].isString,
                let state = GitHub.Issue.State(rawValue: String(json["state"]))
            else { throw .malformedResponse }
            return .init(number: number, nodeID: String(json["node_id"]), title: String(json["title"]), state: state)
        }
    }
#endif
