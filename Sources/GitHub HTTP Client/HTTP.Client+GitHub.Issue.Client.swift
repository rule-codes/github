#if HTTPClient
    import Byte
    public import GitHub
    public import HTTP
    public import HTTP_Client
    import IETF_RFC_3339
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
                },
                comments: { (request: GitHub.Issue.Comments) async throws(Failure) -> [GitHub.Issue.Comments.Entry] in
                    var entries: [GitHub.Issue.Comments.Entry] = []
                    for page in 1...Self.pages {
                        var query = "?per_page=\(Self.size)&page=\(page)"
                        if let since = request.since { query += "&since=\(since.description)" }
                        let response = try await Self.send(.get, in: request.repository, "/issues/\(request.number)/comments" + query, nil, over: http, token: token)
                        let read: [GitHub.Issue.Comments.Entry]
                        do throws(GitHub.Issue.Error) {
                            read = try Self.entries(response.content)
                        } catch {
                            throw .right(error)
                        }
                        entries += read
                        if read.count < Self.size { break }
                    }
                    return entries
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
            _ members: [(String, JSON)]?,
            over http: HTTP.Client,
            token: String
        ) async throws(Failure) -> IETF.RFC.`9110`.Message.Response<[Byte]> {
            guard
                let slug = GitHub.Wire.path(repository),
                let message = GitHub.Wire.message(
                    method,
                    "\(GitHub.Wire.origin)/repos/\(slug)\(path)",
                    token: token,
                    content: members.map { JSON.object($0).serialize(as: [UInt8].self).map { Byte($0) } }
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

        /// The most pages of comments read for one issue, and the comments on a page.
        static var pages: Int { 10 }

        static var size: Int { 100 }

        static func entries(_ content: [Byte]?) throws(GitHub.Issue.Error) -> [GitHub.Issue.Comments.Entry] {
            guard let content else { throw .malformedResponse }
            let json: JSON
            do throws(JSON.Error) {
                json = try JSON.parse(content)
            } catch {
                throw .malformedResponse
            }
            guard let elements = json.array else { throw .malformedResponse }
            var entries: [GitHub.Issue.Comments.Entry] = []
            for element in elements {
                guard let id = Int64(element["id"]), element["body"].isString, element["user"]["login"].isString else { throw .malformedResponse }
                let created: IETF.RFC.`3339`.DateTime
                do throws(IETF.RFC.`3339`.DateTime.Error) {
                    created = try IETF.RFC.`3339`.DateTime(String(element["created_at"]))
                } catch {
                    throw .malformedResponse
                }
                let app = element["performed_via_github_app"]["slug"]
                entries.append(
                    .init(
                        id: id,
                        body: String(element["body"]),
                        author: String(element["user"]["login"]),
                        association: String(element["author_association"]),
                        app: app.isString ? String(app) : nil,
                        created: created,
                        address: String(element["html_url"])
                    )
                )
            }
            return entries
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
