#if HTTPClient
    import Byte
    import GitHub_HTTP_Client
    import HTTP
    import HTTP_Client
    import IETF_RFC_3339
    import IETF_RFC_9110
    import JSON
    import Tagged
    import Testing

    extension GitHub.Issue.Client {
        @Suite
        struct Transport {
            typealias Failure = Either<Async.Lifecycle.Error, GitHub.Issue.Error>

            static let repository = GitHub.Repository.Slug(owner: .init("acme"), name: .init("widgets"))

            static func answer(_ status: IETF.RFC.`9110`.Status, _ text: String) -> IETF.RFC.`9110`.Message.Response<[Byte]> {
                .init(status: status, content: [Byte](utf8: text))
            }
        }
    }

    extension GitHub.Issue.Client.Transport {
        typealias Client = GitHub.Issue.Client

        @Test
        func `opening posts the title, the body and the labels, and reads the issue GitHub made`() async throws {
            let authorization = try IETF.RFC.`9110`.Field(name: "Authorization", value: "Bearer secret")
            let http = HTTP.Client.answered { request in
                #expect(request.method == .post)
                #expect(request.target.reference == "https://api.github.com/repos/acme/widgets/issues")
                #expect(request.headers.contains(authorization))
                do throws(JSON.Error) {
                    #expect(try JSON.parse(request.content ?? []) == ["title": "T", "body": "B", "labels": ["ci"]])
                } catch {
                    Issue.record("the body is not JSON")
                }
                return Self.answer(.created, #"{"number": 7, "node_id": "I_abc", "title": "T", "state": "open"}"#)
            }

            let issue = try await Client(http: http, token: "secret").open(
                .init(repository: Self.repository, title: "T", body: "B", labels: ["ci"])
            )

            #expect(issue == .init(number: 7, nodeID: "I_abc", title: "T", state: .open))
        }

        @Test
        func `commenting posts the body to the issue's comments`() async throws {
            let http = HTTP.Client.answered { request in
                #expect(request.method == .post)
                #expect(request.target.reference == "https://api.github.com/repos/acme/widgets/issues/7/comments")
                do throws(JSON.Error) {
                    #expect(try JSON.parse(request.content ?? []) == ["body": "again"])
                } catch {
                    Issue.record("the body is not JSON")
                }
                return Self.answer(.created, "{}")
            }

            try await Client(http: http, token: "secret").comment(
                .init(repository: Self.repository, number: 7, body: "again")
            )
        }

        @Test
        func `closing patches the issue's state`() async throws {
            let http = HTTP.Client.answered { request in
                #expect(request.method == .patch)
                #expect(request.target.reference == "https://api.github.com/repos/acme/widgets/issues/7")
                do throws(JSON.Error) {
                    #expect(try JSON.parse(request.content ?? []) == ["state": "closed"])
                } catch {
                    Issue.record("the body is not JSON")
                }
                return Self.answer(.ok, "{}")
            }

            try await Client(http: http, token: "secret").update(
                .init(repository: Self.repository, number: 7, state: .closed)
            )
        }

        @Test
        func `a repository that is not two safe path segments is refused before anything is sent`() async throws {
            let http = HTTP.Client.answered { _ in
                Issue.record("nothing should be sent")
                return Self.answer(.ok, "{}")
            }

            await #expect(throws: Failure.right(.transport)) {
                try await Client(http: http, token: "secret").comment(
                    .init(repository: .init(owner: .init("acme"), name: .init("..")), number: 7, body: "x")
                )
            }
        }

        @Test
        func `each failing status fails with its own error, and an answer without a number is malformed`()
            async throws
        {
            let answers: [(IETF.RFC.`9110`.Status, GitHub.Issue.Error)] = [
                (.unauthorized, .authentication),
                (.forbidden, .forbidden),
                (.notFound, .notFound),
                (.unprocessableContent, .unprocessable),
                (.internalServerError, .rejected),
                (.created, .malformedResponse),
            ]
            for (status, error) in answers {
                let http = HTTP.Client.answered { _ in Self.answer(status, "{}") }

                await #expect(throws: Failure.right(error)) {
                    _ = try await Client(http: http, token: "secret").open(
                        .init(repository: Self.repository, title: "T", body: "B")
                    )
                }
            }
        }
    }

    extension GitHub.Issue.Client.Transport {
        @Test
        func `listing comments reads who wrote each, their association and the app it came through`() async throws {
            let http = HTTP.Client.answered { request in
                #expect(request.method == .get)
                #expect(request.target.reference == "https://api.github.com/repos/acme/widgets/issues/7/comments?per_page=100&page=1&since=2026-12-11T08:00:00Z")
                return Self.answer(
                    .ok,
                    #"""
                    [{"id": 1, "body": "Job 3: done", "user": {"login": "coen"}, "author_association": "MEMBER",
                      "performed_via_github_app": {"slug": "claude"}, "created_at": "2026-12-11T08:01:02Z", "html_url": "https://x/1"},
                     {"id": 2, "body": "hi", "user": {"login": "someone"}, "author_association": "NONE",
                      "performed_via_github_app": null, "created_at": "2026-12-11T08:03:04Z", "html_url": "https://x/2"}]
                    """#
                )
            }

            let comments = try await Client(http: http, token: "secret").comments(
                .init(repository: Self.repository, number: .init(7), since: try IETF.RFC.`3339`.DateTime("2026-12-11T08:00:00Z"))
            )

            #expect(comments.map(\.id.underlying) == [1, 2])
            #expect(comments.map(\.app) == ["claude", nil])
            #expect(comments.map(\.association) == ["MEMBER", "NONE"])
            #expect(comments.map(\.author.underlying) == ["coen", "someone"])
            #expect(comments[0].created == (try IETF.RFC.`3339`.DateTime("2026-12-11T08:01:02Z")))
        }
    }
#endif
