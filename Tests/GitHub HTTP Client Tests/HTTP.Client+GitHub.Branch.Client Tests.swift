#if HTTPClient
    import Byte
    import GitHub_HTTP_Client
    import HTTP
    import HTTP_Client
    import IETF_RFC_9110
    import Tagged
    import Testing

    extension GitHub.Branch.Client {
        @Suite
        struct Transport {
            typealias Failure = Either<Async.Lifecycle.Error, GitHub.Branch.Error>

            static let repository = GitHub.Repository.Slug(owner: .init("acme"), name: .init("widgets"))

            static func answer(_ status: IETF.RFC.`9110`.Status, _ text: String) -> IETF.RFC.`9110`.Message.Response<[Byte]> {
                .init(status: status, content: [Byte](utf8: text))
            }
        }
    }

    extension GitHub.Branch.Client.Transport {
        typealias Client = GitHub.Branch.Client

        @Test
        func `listing reads each branch's name, head commit and protection`() async throws {
            let http = HTTP.Client.answered { request in
                #expect(request.method == .get)
                #expect(request.target.reference == "https://api.github.com/repos/acme/widgets/branches?per_page=100&page=1")
                return Self.answer(
                    .ok,
                    #"[{"name": "main", "commit": {"sha": "aaa"}, "protected": true}, {"name": "claude/job-1", "commit": {"sha": "bbb"}, "protected": false}]"#
                )
            }

            let branches = try await Client(http: http, token: "secret").list(Self.repository)

            #expect(branches == [.init(name: "main", commit: "aaa", protected: true), .init(name: "claude/job-1", commit: "bbb", protected: false)])
        }

        @Test
        func `a branch's head reads its commit and that commit's tree`() async throws {
            let http = HTTP.Client.answered { request in
                #expect(request.target.reference == "https://api.github.com/repos/acme/widgets/branches/claude/job-1")
                return Self.answer(.ok, #"{"name": "claude/job-1", "commit": {"sha": "bbb", "commit": {"tree": {"sha": "ttt"}}}}"#)
            }

            let head = try await Client(http: http, token: "secret").head(.init(repository: Self.repository, name: "claude/job-1"))

            #expect(head == .init(name: "claude/job-1", commit: "bbb", tree: "ttt"))
        }

        @Test
        func `comparing reads how far the head is ahead of the base and behind it`() async throws {
            let http = HTTP.Client.answered { request in
                #expect(request.target.reference == "https://api.github.com/repos/acme/widgets/compare/main...claude/job-1?per_page=1")
                return Self.answer(.ok, #"{"status": "diverged", "ahead_by": 2, "behind_by": 3}"#)
            }

            let comparison = try await Client(http: http, token: "secret").compare(.init(repository: Self.repository, base: "main", head: "claude/job-1"))

            #expect(comparison == .init(ahead: 2, behind: 3))
        }

        @Test
        func `deleting deletes the branch's reference`() async throws {
            let http = HTTP.Client.answered { request in
                #expect(request.method == .delete)
                #expect(request.target.reference == "https://api.github.com/repos/acme/widgets/git/refs/heads/job-7")
                return Self.answer(.noContent, "")
            }

            try await Client(http: http, token: "secret").delete(.init(repository: Self.repository, name: "job-7"))
        }

        @Test
        func `a branch name with an unsafe segment is refused before anything is sent`() async throws {
            let http = HTTP.Client.answered { _ in
                Issue.record("nothing should be sent")
                return Self.answer(.noContent, "")
            }

            for name: GitHub.Branch.Name in ["claude/../main", "a?b", "", "a//b"] {
                await #expect(throws: Failure.right(.transport)) {
                    try await Client(http: http, token: "secret").delete(.init(repository: Self.repository, name: name))
                }
            }
        }

        @Test
        func `each failing status fails with its own error, and a comparison without counts is malformed`() async throws {
            let answers: [(IETF.RFC.`9110`.Status, GitHub.Branch.Error)] = [
                (.unauthorized, .authentication),
                (.forbidden, .forbidden),
                (.notFound, .notFound),
                (.unprocessableContent, .unprocessable),
                (.internalServerError, .rejected),
                (.ok, .malformedResponse),
            ]
            for (status, error) in answers {
                let http = HTTP.Client.answered { _ in Self.answer(status, "{}") }

                await #expect(throws: Failure.right(error)) {
                    _ = try await Client(http: http, token: "secret").compare(.init(repository: Self.repository, base: "main", head: "job-1"))
                }
            }
        }
    }
#endif
