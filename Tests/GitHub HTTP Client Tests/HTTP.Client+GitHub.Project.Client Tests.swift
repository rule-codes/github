#if HTTPClient
    import Byte
    import GitHub_HTTP_Client
    import HTTP
    import HTTP_Client
    import IETF_RFC_9110
    import JSON
    import Testing

    extension GitHub.Project.Client {
        @Suite
        struct Transport {
            static let request = GitHub.Project.AddItem(projectNodeID: "PVT_1", contentNodeID: "I_abc")
        }
    }

    extension GitHub.Project.Client.Transport {
        typealias Client = GitHub.Project.Client

        @Test
        func `adding posts the mutation with both node ids as variables, and reads the item's id`() async throws {
            let http = HTTP.Client.answered { request in
                #expect(request.method == .post)
                #expect(request.target.reference == "https://api.github.com/graphql")
                do throws(JSON.Error) {
                    let json = try JSON.parse(request.content ?? [])
                    #expect(String(json["query"]) == GitHub.Project.AddItem.mutation)
                    #expect(json["variables"] == ["projectId": "PVT_1", "contentId": "I_abc"])
                } catch {
                    Issue.record("the body is not JSON")
                }
                return .init(
                    status: .ok,
                    content: [Byte](utf8: #"{"data":{"addProjectV2ItemById":{"item":{"id":"PVTI_9"}}}}"#)
                )
            }

            #expect(try await Client(http: http, token: "secret").add(Self.request) == .init(id: "PVTI_9"))
        }

        @Test
        func `an answer of 200 with errors and no item is a failure`() async throws {
            let http = HTTP.Client.answered { _ in
                .init(status: .ok, content: [Byte](utf8: #"{"data":null,"errors":[{"message":"no"}]}"#))
            }

            do {
                _ = try await Client(http: http, token: "secret").add(Self.request)
                Issue.record("an answer without an item was read as added")
            } catch {
                guard case .right(.graphql) = error else {
                    Issue.record("the failure is \(error)")
                    return
                }
            }
        }

        @Test
        func `an answer of 403, or of 200 with an error of type FORBIDDEN, is forbidden`() async throws {
            for (status, body) in [
                (IETF.RFC.`9110`.Status.forbidden, "{}"),
                (.ok, #"{"data":{"addProjectV2ItemById":null},"errors":[{"type":"FORBIDDEN"}]}"#),
            ] {
                try await Self.forbidden(status, body)
            }
        }

        static func forbidden(_ status: IETF.RFC.`9110`.Status, _ body: String) async throws {
            let http = HTTP.Client.answered { _ in .init(status: status, content: [Byte](utf8: body)) }

            do {
                _ = try await Client(http: http, token: "secret").add(Self.request)
                Issue.record("a refusal was read as added")
            } catch {
                guard case .right(.forbidden) = error else {
                    Issue.record("the failure is \(error)")
                    return
                }
            }
        }
    }
#endif
