#if HTTPClient
    import Byte
    import GitHub_HTTP_Client
    import HTTP
    import HTTP_Client
    import JSON
    import IETF_RFC_9110
    import Tagged
    import Testing

    extension GitHub.Workflow.Dispatch.Client {
        @Suite
        struct Transport {
            typealias Failure = Either<Async.Lifecycle.Error, GitHub.Workflow.Dispatch.Error>

            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension GitHub.Workflow.Dispatch.Client.Transport.Unit {
        typealias Client = GitHub.Workflow.Dispatch.Client
        typealias Transport = GitHub.Workflow.Dispatch.Client.Transport

        @Test
        func `the request is a POST of the workflow's dispatches with the bearer token and a JSON body`()
            async throws
        {
            let authorization = try IETF.RFC.`9110`.Field(name: "Authorization", value: "Bearer secret")
            let type = try IETF.RFC.`9110`.Field(name: "Content-Type", value: "application/json")
            let http = HTTP.Client.answered { request in
                #expect(request.method == .post)
                #expect(
                    request.target.reference
                        == "https://api.github.com/repos/acme/widgets/actions/workflows/release.yml/dispatches"
                )
                #expect(request.headers.contains(authorization))
                #expect(request.headers.contains(type))
                do throws(JSON.Error) {
                    #expect(try JSON.parse(request.content ?? []) == ["ref": "main", "inputs": ["channel": "beta", "version": "1.2.0"]])
                } catch {
                    Issue.record("the body is not JSON")
                }
                return Transport.noContent
            }

            try await Client(http: http, token: "secret").dispatch(
                Transport.request(.file("release.yml"), inputs: ["version": "1.2.0", "channel": "beta"])
            )
        }

        @Test
        func `a workflow named by its ID goes in the path as its number, and no inputs send no inputs`()
            async throws
        {
            let http = HTTP.Client.answered { request in
                #expect(
                    request.target.reference
                        == "https://api.github.com/repos/acme/widgets/actions/workflows/161335/dispatches"
                )
                do throws(JSON.Error) {
                    #expect(try JSON.parse(request.content ?? []) == ["ref": "main"])
                } catch {
                    Issue.record("the body is not JSON")
                }
                return Transport.noContent
            }

            try await Client(http: http, token: "secret").dispatch(Transport.request(.id(.init(161335))))
        }
    }

    extension GitHub.Workflow.Dispatch.Client.Transport.`Edge Case` {
        typealias Client = GitHub.Workflow.Dispatch.Client
        typealias Transport = GitHub.Workflow.Dispatch.Client.Transport

        @Test
        func `a workflow file that is not one path segment is refused before anything is sent`() async throws {
            let http = HTTP.Client.answered { _ in
                Issue.record("nothing should be sent")
                return Transport.noContent
            }

            for name in ["../ci.yml", "a/b.yml", "", "..", "ci yml"] {
                await #expect(throws: Transport.Failure.right(.transport)) {
                    try await Client(http: http, token: "secret").dispatch(Transport.request(.file(name)))
                }
            }
        }

        @Test
        func `a transport failure fails with transport`() async throws {
            let http = HTTP.Client { _ throws(HTTP.Client.Error) in throw .unreachable }

            await #expect(throws: Transport.Failure.right(.transport)) {
                try await Client(http: http, token: "secret").dispatch(Transport.request(.file("ci.yml")))
            }
        }

        @Test
        func `each failing status fails with its own error`() async throws {
            let answers: [(IETF.RFC.`9110`.Status, GitHub.Workflow.Dispatch.Error)] = [
                (.unauthorized, .authentication),
                (.forbidden, .forbidden),
                (.notFound, .notFound),
                (.unprocessableContent, .unprocessable),
                (.internalServerError, .rejected),
            ]
            for (status, error) in answers {
                let http = HTTP.Client.answered { _ in
                    IETF.RFC.`9110`.Message.Response(status: status, content: [Byte](utf8: "{}"))
                }

                await #expect(throws: Transport.Failure.right(error)) {
                    try await Client(http: http, token: "secret").dispatch(Transport.request(.file("ci.yml")))
                }
            }
        }
    }

    extension GitHub.Workflow.Dispatch.Client.Transport {
        static let noContent = IETF.RFC.`9110`.Message.Response<[Byte]>(status: .noContent, content: nil)

        static func request(
            _ workflow: GitHub.Workflow.Identifier,
            inputs: [String: String] = [:]
        ) -> GitHub.Workflow.Dispatch {
            .init(
                repository: .init(owner: .init("acme"), name: .init("widgets")),
                workflow: workflow,
                ref: "main",
                inputs: inputs
            )
        }
    }
#endif
