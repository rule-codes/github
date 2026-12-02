#if HTTPClient
    import Byte
    import GitHub_HTTP_Client
    import HTTP
    import HTTP_Client
    import RFC_9110
    import Tagged
    import Testing

    extension GitHub.Organization.Repositories.Client {
        @Suite
        struct Transport {
            typealias Failure = Either<Async.Lifecycle.Error, GitHub.Organization.Repositories.Page.Error>

            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension GitHub.Organization.Repositories.Client.Transport.Unit {
        typealias Client = GitHub.Organization.Repositories.Client
        typealias Transport = GitHub.Organization.Repositories.Client.Transport

        @Test
        func `the request is a GET of the organization's repositories on api.github.com with the bearer token`()
            async throws
        {
            let authorization = try IETF.RFC.`9110`.Field(name: "Authorization", value: "Bearer secret")
            let agent = try IETF.RFC.`9110`.Field(name: "User-Agent", value: "swift-github")
            let answer = try Transport.response(body: Transport.body([(1, "alpha")]))
            let http = HTTP.Client.answered { request in
                #expect(request.method == .get)
                #expect(
                    request.target.reference
                        == "https://api.github.com/orgs/acme/repos?type=all&per_page=100&page=1"
                )
                #expect(request.headers.contains(authorization))
                #expect(request.headers.contains(agent))
                return answer
            }

            _ = try await Client(http: http, token: "secret").page(Transport.request(page: .first))
        }

        @Test
        func `one page decodes the repositories and has no next request`() async throws {
            let answer = try Transport.response(body: Transport.body([(2, "beta"), (1, "alpha")]))
            let http = HTTP.Client.answered { _ in answer }

            let page = try await Client(http: http, token: "secret").page(Transport.request(page: .first))

            #expect(page.response.repositories.map(\.id.underlying) == [2, 1])
            #expect(page.response.repositories.map(\.name.underlying) == ["beta", "alpha"])
            #expect(page.response.repositories.first?.visibility == .public)
            #expect(page.next == nil)
        }

        @Test
        func `two pages are followed through the next link in the Link field`() async throws {
            let first = try Transport.response(
                body: Transport.body([(1, "alpha"), (2, "beta")]),
                link: #"<https://api.github.com/organizations/7/repos?type=all&per_page=100&page=2>; rel="next", "#
                    + #"<https://api.github.com/organizations/7/repos?type=all&per_page=100&page=2>; rel="last""#
            )
            let second = try Transport.response(
                body: Transport.body([(3, "gamma")]),
                link: #"<https://api.github.com/organizations/7/repos?type=all&per_page=100&page=1>; rel="prev", "#
                    + #"<https://api.github.com/organizations/7/repos?type=all&per_page=100&page=1>; rel="first""#
            )
            let http = HTTP.Client.answered { request in
                request.target.reference?.hasSuffix("&page=2") == true ? second : first
            }
            let client = Client(http: http, token: "secret")

            let page = try await client.page(Transport.request(page: .first))
            #expect(page.next == Transport.request(page: try #require(GitHub.Page.Number(rawValue: 2))))

            let repositories = try await client.all(
                Transport.request(page: .first),
                limit: .init(
                    pages: try #require(.init(rawValue: 5)),
                    items: try #require(.init(rawValue: 10))
                ),
                duplicate: .reject,
                order: .server
            )
            #expect(repositories.map(\.name.underlying) == ["alpha", "beta", "gamma"])
        }
    }

    extension GitHub.Organization.Repositories.Client.Transport.`Edge Case` {
        typealias Client = GitHub.Organization.Repositories.Client
        typealias Transport = GitHub.Organization.Repositories.Client.Transport

        @Test
        func `a body that is not a list of repositories fails with malformedResponse`() async throws {
            let answer = try Transport.response(body: [Byte](utf8: #"[{"id":1,"name":"alpha"}]"#))
            let http = HTTP.Client.answered { _ in answer }

            await #expect(throws: Transport.Failure.right(.malformedResponse)) {
                try await Client(http: http, token: "secret").page(Transport.request(page: .first))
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
            let answers: [(IETF.RFC.`9110`.Status, GitHub.Organization.Repositories.Page.Error)] = [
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

    extension GitHub.Organization.Repositories.Client.Transport {
        static func request(page: GitHub.Page.Number) -> GitHub.Organization.Repositories.Request {
            .init(organization: .init("acme"), type: .all, page: page, size: .maximum)
        }

        static func body(_ repositories: [(id: Int, name: String)]) -> [Byte] {
            let items = repositories.map { repository in
                #"{"id":\#(repository.id),"name":"\#(repository.name)","archived":false,"disabled":false,"#
                    + #""fork":false,"visibility":"public","owner":{"login":"acme"}}"#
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
