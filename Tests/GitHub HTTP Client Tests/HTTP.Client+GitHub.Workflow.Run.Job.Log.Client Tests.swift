#if HTTPClient
    import Byte
    import GitHub_HTTP_Client
    import HTTP
    import HTTP_Client
    import IETF_RFC_9110
    import Tagged
    import Testing

    extension GitHub.Workflow.Run.Job.Log.Client {
        @Suite
        struct Transport {
            typealias Failure = Either<Async.Lifecycle.Error, GitHub.Workflow.Run.Job.Log.Error>

            static let request = GitHub.Workflow.Run.Job.Log(
                repository: .init(owner: .init("acme"), name: .init("widgets")),
                job: 42
            )

            static func redirect(to location: String) throws -> IETF.RFC.`9110`.Message.Response<[Byte]> {
                var headers = IETF.RFC.`9110`.Message.Headers()
                headers.append(try .init(name: "Location", value: location))
                return .init(status: .found, headers: headers, content: nil)
            }
        }
    }

    extension GitHub.Workflow.Run.Job.Log.Client.Transport {
        typealias Client = GitHub.Workflow.Run.Job.Log.Client

        @Test
        func `the log is read where GitHub redirects to, and the token does not go there`() async throws {
            let redirect = try Self.redirect(to: "https://logs.example/kept?sig=1")
            let authorization = IETF.RFC.`9110`.Field.Name(unchecked: "Authorization")
            let http = HTTP.Client.answered { request in
                if request.target.reference == "https://api.github.com/repos/acme/widgets/actions/jobs/42/logs" {
                    #expect(request.headers[authorization].first?.text == "Bearer secret")
                    return redirect
                }
                #expect(request.target.reference == "https://logs.example/kept?sig=1")
                #expect(request.headers[authorization].isEmpty)
                return .init(status: .ok, content: [Byte](utf8: "line 1\nline 2"))
            }

            #expect(try await Client(http: http, token: "secret").text(Self.request) == "line 1\nline 2")
        }

        @Test
        func `a redirect to an address that is not https is malformed, and nothing is asked there`() async throws {
            let redirect = try Self.redirect(to: "http://logs.example/kept")
            let http = HTTP.Client.answered { request in
                #expect(request.target.reference?.hasPrefix("https://api.github.com/") == true)
                return redirect
            }

            await #expect(throws: Failure.right(.malformedResponse)) {
                _ = try await Client(http: http, token: "secret").text(Self.request)
            }
        }

        @Test
        func `each failing status fails with its own error`() async throws {
            let answers: [(IETF.RFC.`9110`.Status, GitHub.Workflow.Run.Job.Log.Error)] = [
                (.unauthorized, .authentication),
                (.forbidden, .forbidden),
                (.notFound, .notFound),
                (.internalServerError, .rejected),
            ]
            for (status, error) in answers {
                let http = HTTP.Client.answered { _ in .init(status: status, content: nil) }

                await #expect(throws: Failure.right(error)) {
                    _ = try await Client(http: http, token: "secret").text(Self.request)
                }
            }
        }
    }
#endif
