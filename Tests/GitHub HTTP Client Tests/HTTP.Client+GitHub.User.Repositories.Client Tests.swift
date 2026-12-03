#if HTTPClient
    import Byte
    import GitHub_HTTP_Client
    import HTTP
    import HTTP_Client
    import RFC_3339
    import RFC_9110
    import Tagged
    import Testing

    extension GitHub.User.Repositories.Client {
        @Suite
        struct Transport {
            typealias Failure = Either<Async.Lifecycle.Error, GitHub.User.Repositories.Page.Error>

            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension GitHub.User.Repositories.Client.Transport.Unit {
        typealias Client = GitHub.User.Repositories.Client
        typealias Transport = GitHub.User.Repositories.Client.Transport

        @Test
        func `the request is a GET of the account's repositories with its filters and the bearer token`()
            async throws
        {
            let authorization = try IETF.RFC.`9110`.Field(name: "Authorization", value: "Bearer secret")
            let answer = try Transport.response(body: Transport.body([(1, "alpha")]))
            let http = HTTP.Client.answered { request in
                #expect(request.method == .get)
                #expect(
                    request.target.reference
                        == "https://api.github.com/user/repos?affiliation=owner,collaborator&sort=full_name"
                        + "&direction=asc&per_page=100&page=1"
                )
                #expect(request.headers.contains(authorization))
                return answer
            }

            _ = try await Client(http: http, token: "secret").page(
                .init(
                    affiliation: "owner,collaborator",
                    sort: .fullName,
                    direction: .ascending,
                    page: .first,
                    size: .maximum
                )
            )
        }

        @Test
        func `a request without filters lists with GitHub's defaults`() async throws {
            let answer = try Transport.response(body: Transport.body([]))
            let http = HTTP.Client.answered { request in
                #expect(request.target.reference == "https://api.github.com/user/repos")
                return answer
            }

            let page = try await Client(http: http, token: "secret").page(.init())
            #expect(page.response.repositories.isEmpty)
            #expect(page.next == nil)
        }

        @Test
        func `one page decodes each repository's metadata`() async throws {
            let answer = try Transport.response(body: Transport.body([(2, "beta"), (1, "alpha")]))
            let http = HTTP.Client.answered { _ in answer }

            let page = try await Client(http: http, token: "secret").page(Transport.request(page: .first))

            #expect(page.response.repositories.map(\.id.underlying) == [2, 1])
            let repository = try #require(page.response.repositories.first)
            #expect(repository.name.underlying == "beta")
            #expect(repository.fullName == "octo/beta")
            #expect(repository.owner.login.underlying == "octo")
            #expect(repository.owner.type == "User")
            #expect(repository.homepage == nil)
            #expect(repository.description == "A widget")
            #expect(repository.isPrivate)
            #expect(repository.visibility == .private)
            #expect(repository.topics == ["swift", "tools"])
            #expect(repository.license?.spdxID == "AGPL-3.0")
            #expect(repository.license?.url == nil)
            #expect(repository.stargazersCount == 3)
            #expect(repository.createdAt.rawValue == "2026-12-01T18:16:16Z")
            #expect(repository.pushedAt == nil)
            #expect(page.next == nil)
        }

        @Test
        func `two pages are followed through the next link and keep the request's filters`() async throws {
            let first = try Transport.response(
                body: Transport.body([(1, "alpha"), (2, "beta")]),
                link: #"<https://api.github.com/user/repos?type=owner&per_page=2&page=2>; rel="next", "#
                    + #"<https://api.github.com/user/repos?type=owner&per_page=2&page=2>; rel="last""#
            )
            let second = try Transport.response(
                body: Transport.body([(3, "gamma")]),
                link: #"<https://api.github.com/user/repos?type=owner&per_page=2&page=1>; rel="prev""#
            )
            let http = HTTP.Client.answered { request in
                request.target.reference?.hasSuffix("&page=2") == true ? second : first
            }
            let client = Client(http: http, token: "secret")
            let size = try #require(GitHub.Page.Size(rawValue: 2))
            let request = GitHub.User.Repositories.Request(type: .owner, page: .first, size: size)

            let page = try await client.page(request)
            #expect(
                page.next
                    == .init(type: .owner, page: try #require(GitHub.Page.Number(rawValue: 2)), size: size)
            )

            let repositories = try await client.all(
                request,
                limit: .init(
                    pages: try #require(.init(rawValue: 5)),
                    items: try #require(.init(rawValue: 10))
                )
            )
            #expect(repositories.map(\.name.underlying) == ["alpha", "beta", "gamma"])
        }
    }

    extension GitHub.User.Repositories.Client.Transport.`Edge Case` {
        typealias Client = GitHub.User.Repositories.Client
        typealias Transport = GitHub.User.Repositories.Client.Transport

        @Test
        func `a body that is not a list of repositories fails with malformedResponse`() async throws {
            let answer = try Transport.response(body: [Byte](utf8: #"[{"id":1,"name":"alpha"}]"#))
            let http = HTTP.Client.answered { _ in answer }

            await #expect(throws: Transport.Failure.right(.malformedResponse)) {
                try await Client(http: http, token: "secret").page(Transport.request(page: .first))
            }
        }

        @Test
        func `an affiliation outside GitHub's grammar is refused before anything is sent`() async throws {
            let http = HTTP.Client.answered { _ in
                Issue.record("nothing should be sent")
                return IETF.RFC.`9110`.Message.Response(status: .ok, content: [Byte](utf8: "[]"))
            }

            await #expect(throws: Transport.Failure.right(.transport)) {
                try await Client(http: http, token: "secret").page(.init(affiliation: "owner&type=all"))
            }
        }

        @Test
        func `a transport failure fails with transport`() async throws {
            let http = HTTP.Client { _ throws(HTTP.Client.Error) in throw .unreachable }

            await #expect(throws: Transport.Failure.right(.transport)) {
                try await Client(http: http, token: "secret").page(Transport.request(page: .first))
            }
        }

        @Test
        func `a 401 fails with authentication, a 403 with forbidden, and another status with rejected`() async throws {
            let answers: [(IETF.RFC.`9110`.Status, GitHub.User.Repositories.Page.Error)] = [
                (.unauthorized, .authentication),
                (.forbidden, .forbidden),
                (.notFound, .rejected),
            ]
            for (status, error) in answers {
                let http = HTTP.Client.answered { _ in
                    IETF.RFC.`9110`.Message.Response(status: status, content: [Byte](utf8: "{}"))
                }

                await #expect(throws: Transport.Failure.right(error)) {
                    try await Client(http: http, token: "secret").page(Transport.request(page: .first))
                }
            }
        }
    }

    extension GitHub.User.Repositories.Client.Transport {
        static func request(page: GitHub.Page.Number) -> GitHub.User.Repositories.Request {
            .init(page: page, size: .maximum)
        }

        static func body(_ repositories: [(id: Int, name: String)]) -> [Byte] {
            let items = repositories.map { repository in
                #"{"id":\#(repository.id),"node_id":"R_\#(repository.id)","name":"\#(repository.name)","#
                    + #""full_name":"octo/\#(repository.name)","#
                    + #""owner":{"login":"octo","id":9,"node_id":"U_9","#
                    + #""avatar_url":"https://avatars.githubusercontent.com/u/9?v=4","gravatar_id":"","#
                    + #""url":"https://api.github.com/users/octo","html_url":"https://github.com/octo","#
                    + #""type":"User","site_admin":false},"#
                    + #""html_url":"https://github.com/octo/\#(repository.name)","#
                    + #""url":"https://api.github.com/repos/octo/\#(repository.name)","#
                    + #""homepage":"","description":"A widget","private":true,"fork":false,"archived":false,"#
                    + #""disabled":false,"is_template":false,"has_issues":true,"has_projects":true,"#
                    + #""has_downloads":true,"has_wiki":false,"has_pages":false,"allow_forking":true,"#
                    + #""language":"Swift","visibility":"private","default_branch":"main","#
                    + #""topics":["swift","tools"],"#
                    + #""license":{"key":"agpl-3.0","name":"GNU Affero General Public License v3.0","#
                    + #""spdx_id":"AGPL-3.0","url":null,"node_id":"MDc6TGljZW5zZTE="},"#
                    + #""stargazers_count":3,"forks_count":0,"open_issues_count":2,"watchers_count":3,"#
                    + #""size":47,"created_at":"2026-12-01T18:16:16Z","updated_at":"2026-12-01T18:16:42Z","#
                    + #""pushed_at":null}"#
            }
            return [Byte](utf8: "[\(items.joined(separator: ","))]")
        }

        static func response(
            body: [Byte],
            link: String? = nil
        ) throws(IETF.RFC.`9110`.Field.Error) -> IETF.RFC.`9110`.Message.Response<[Byte]> {
            var headers = IETF.RFC.`9110`.Message.Headers()
            if let link {
                headers.append(try .init(name: "Link", value: link))
            }
            return .init(status: .ok, headers: headers, content: body)
        }
    }
#endif
