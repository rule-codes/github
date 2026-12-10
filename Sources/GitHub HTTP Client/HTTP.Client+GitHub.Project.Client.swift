#if HTTPClient
    import Byte
    public import GitHub
    public import HTTP
    public import HTTP_Client
    import IETF_RFC_9110
    import JSON

    extension GitHub.Project.Client {
        public init(http: HTTP.Client, token: String) {
            self.init { (request: GitHub.Project.AddItem) async throws(Failure) -> GitHub.Project.Item in
                let content = JSON.object([
                    ("query", .string(GitHub.Project.AddItem.mutation)),
                    (
                        "variables",
                        .object([
                            ("projectId", .string(request.projectNodeID)),
                            ("contentId", .string(request.contentNodeID)),
                        ])
                    ),
                ])
                guard
                    let message = GitHub.Wire.message(
                        .post,
                        "\(GitHub.Wire.origin)/graphql",
                        token: token,
                        content: content.serialize(as: [UInt8].self).map { Byte($0) }
                    )
                else { throw .right(.transport("the request could not be written")) }

                let response: IETF.RFC.`9110`.Message.Response<[Byte]>
                do throws(HTTP.Client.Error) {
                    response = try await http.send(message)
                } catch {
                    guard !Task<Never, Never>.isCancelled else { throw .left(.cancelled) }
                    throw .right(.transport("\(error)"))
                }
                do throws(GitHub.Project.Error) {
                    return try Self.item(response)
                } catch {
                    throw .right(error)
                }
            }
        }
    }

    extension GitHub.Project.Client {
        typealias Failure = Either<Async.Lifecycle.Error, GitHub.Project.Error>

        static func item(
            _ response: IETF.RFC.`9110`.Message.Response<[Byte]>
        ) throws(GitHub.Project.Error) -> GitHub.Project.Item {
            let text = GitHub.Wire.text(response.content)
            let reason = "GitHub answered \(response.status.code) \(text.prefix(300))"
            guard response.status.code != 401, response.status.code != 403 else { throw .forbidden(reason) }
            guard response.status.isSuccessful else { throw .transport(reason) }
            let json: JSON
            do throws(JSON.Error) {
                json = try JSON.parse(response.content ?? [])
            } catch {
                throw .graphql(reason)
            }
            let id = json["data"]["addProjectV2ItemById"]["item"]["id"]
            guard id.isString, !String(id).isEmpty else {
                let refused = (json["errors"].array ?? []).contains { String($0["type"]) == "FORBIDDEN" }
                throw refused ? .forbidden(reason) : .graphql(reason)
            }
            return .init(id: String(id))
        }
    }
#endif
