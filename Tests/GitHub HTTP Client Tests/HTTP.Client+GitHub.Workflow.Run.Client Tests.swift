#if HTTPClient
    import Byte
    import GitHub_HTTP_Client
    import HTTP
    import HTTP_Client
    import IETF_RFC_9110
    import Tagged
    import Testing

    extension GitHub.Workflow.Run.Client {
        @Suite
        struct Transport {
            typealias Failure = Either<Async.Lifecycle.Error, GitHub.Workflow.Run.Error>

            static let repository = GitHub.Repository.Slug(owner: .init("acme"), name: .init("widgets"))

            static func answer(_ status: IETF.RFC.`9110`.Status, _ text: String) -> IETF.RFC.`9110`.Message.Response<[Byte]> {
                .init(status: status, content: [Byte](utf8: text))
            }
        }
    }

    extension GitHub.Workflow.Run.Client.Transport {
        typealias Client = GitHub.Workflow.Run.Client

        @Test
        func `a run's summary reads its status and its conclusion`() async throws {
            let http = HTTP.Client.answered { request in
                #expect(request.method == .get)
                #expect(request.target.reference == "https://api.github.com/repos/acme/widgets/actions/runs/48855507198")
                return Self.answer(.ok, #"{"id": 48855507198, "status": "in_progress", "conclusion": null}"#)
            }

            let summary = try await Client(http: http, token: "secret").summary(Self.repository, .init(48_855_507_198))

            #expect(summary == .init(id: .init(48_855_507_198), status: .inProgress, conclusion: nil))
            #expect(!summary.completed)
        }

        @Test
        func `a completed run is read as completed, with its conclusion`() async throws {
            let http = HTTP.Client.answered { _ in Self.answer(.ok, #"{"id": 7, "status": "completed", "conclusion": "success"}"#) }

            let summary = try await Client(http: http, token: "secret").summary(Self.repository, .init(7))

            #expect(summary == .init(id: .init(7), status: .completed, conclusion: "success"))
            #expect(summary.completed)
        }

        @Test
        func `each failing status fails with its own error, and an answer without an id is malformed`() async throws {
            let answers: [(IETF.RFC.`9110`.Status, GitHub.Workflow.Run.Error)] = [
                (.unauthorized, .authentication),
                (.forbidden, .forbidden),
                (.notFound, .notFound),
                (.internalServerError, .rejected),
                (.ok, .malformedResponse),
            ]
            for (status, error) in answers {
                let http = HTTP.Client.answered { _ in Self.answer(status, "{}") }

                await #expect(throws: Failure.right(error)) {
                    _ = try await Client(http: http, token: "secret").summary(Self.repository, .init(7))
                }
            }
        }
    }
#endif
