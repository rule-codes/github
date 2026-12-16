import Byte
import GitHub
import HTTP
import HTTP_Router
import HTTP_Router_Interface
import IETF_RFC_3986
import IETF_RFC_7636
import IETF_RFC_9110
import Interface
import Operation
import Operation_Walk
import Testing

extension GitHub.API {
    @Suite
    struct Test {
        @Suite
        struct Unit {}

        @Suite
        struct Integration {}
    }
}

extension GitHub.API.Test.Unit {
    static let slug = GitHub.Repository.Slug(owner: "rule-codes", name: "github")

    func printed(_ call: GitHub.API.Call) throws -> HTTP.Router.Request {
        let request = try GitHub.API.router.request(for: call)
        #expect(try GitHub.API.router.call(for: request) == call)
        return request
    }

    @Test
    func `the organization's repositories are a page of a list`() throws {
        let request = try printed(.organizations(.repositories(.init(organization: "rule-codes", type: .public, page: .first, size: .maximum))))

        #expect(request.method == .get)
        #expect(request.target.reference == "/orgs/rule-codes/repos?type=public&per_page=100&page=1")
    }

    @Test
    func `each call of a repository is printed under its owner and name`() throws {
        let path = try #require(GitHub.Repository.Path(segments: ["Sources", "GitHub"]))
        let stargazers = try printed(.repositories(.stargazers(.init(owner: "rule-codes", repository: "github", page: .first))))

        #expect(try printed(.repositories(.metadata(Self.slug))).target.reference == "/repos/rule-codes/github")
        #expect(try printed(.repositories(.content(Self.slug, path: path))).target.reference == "/repos/rule-codes/github/contents/Sources/GitHub")
        #expect(stargazers.target.reference == "/repos/rule-codes/github/stargazers?page=1")
        #expect(stargazers.headers[.init(unchecked: "Accept")].first?.text == "application/vnd.github.star+json")
        #expect(try printed(.repositories(.views(Self.slug, per: .day))).target.reference == "/repos/rule-codes/github/traffic/views?per=day")
        #expect(try printed(.repositories(.clones(Self.slug, per: nil))).target.reference == "/repos/rule-codes/github/traffic/clones")
        #expect(try printed(.repositories(.paths(Self.slug))).target.reference == "/repos/rule-codes/github/traffic/popular/paths")
        #expect(try printed(.repositories(.referrers(Self.slug))).target.reference == "/repos/rule-codes/github/traffic/popular/referrers")
    }

    @Test
    func `a branch name keeps its slashes and a comparison names both branches`() throws {
        let delete = try printed(.branches(.delete(Self.slug, name: "claude/fix")))

        #expect(try printed(.branches(.list(.init(repository: Self.slug)))).target.reference == "/repos/rule-codes/github/branches?per_page=100&page=1")
        #expect(try printed(.branches(.head(Self.slug, name: "claude/fix"))).target.reference == "/repos/rule-codes/github/branches/claude/fix")
        #expect(
            try printed(.branches(.compare(.init(repository: Self.slug, base: "main", head: "claude/fix")))).target.reference
                == "/repos/rule-codes/github/compare/main...claude/fix?per_page=1"
        )
        #expect(delete.method == .delete)
        #expect(delete.target.reference == "/repos/rule-codes/github/git/refs/heads/claude/fix")
    }

    @Test
    func `an issue is opened, read, commented on and closed with a JSON body`() throws {
        let open = try printed(.issues(.open(Self.slug, .init(title: "Found", body: "Text", labels: ["bug"]))))
        let comment = try printed(.issues(.comment(Self.slug, number: 7, .init(body: "Done"))))
        let update = try printed(.issues(.update(Self.slug, number: 7, .init(state: .closed))))
        let read = try printed(.issues(.read(Self.slug, number: 7)))

        #expect(open.method == .post)
        #expect(open.target.reference == "/repos/rule-codes/github/issues")
        #expect(text(open.content) == #"{"title":"Found","body":"Text","labels":["bug"]}"#)
        #expect(comment.target.reference == "/repos/rule-codes/github/issues/7/comments")
        #expect(text(comment.content) == #"{"body":"Done"}"#)
        #expect(update.method == .patch)
        #expect(text(update.content) == #"{"state":"closed"}"#)
        #expect(read.method == .get)
        #expect(read.target.reference == "/repos/rule-codes/github/issues/7")
        #expect(
            try printed(.issues(.comments(.init(repository: Self.slug, number: 7)))).target.reference
                == "/repos/rule-codes/github/issues/7/comments?per_page=100&page=1"
        )
    }

    @Test
    func `a workflow is dispatched by file and a run's jobs and a job's log are read`() throws {
        let dispatch = try printed(.workflows(.dispatch(Self.slug, workflow: .file("ci.yml"), .init(ref: "main", inputs: ["b": "2", "a": "1"]))))

        #expect(dispatch.method == .post)
        #expect(dispatch.target.reference == "/repos/rule-codes/github/actions/workflows/ci.yml/dispatches")
        #expect(text(dispatch.content) == #"{"ref":"main","inputs":{"a":"1","b":"2"}}"#)
        #expect(
            try printed(.workflows(.jobs(.init(repository: Self.slug, run: 42)))).target.reference
                == "/repos/rule-codes/github/actions/runs/42/jobs?per_page=100&page=1"
        )
        #expect(try printed(.workflows(.log(Self.slug, job: 9))).target.reference == "/repos/rule-codes/github/actions/jobs/9/logs")
    }

    @Test
    func `a workflow's runs are a page of a list`() throws {
        let size = try #require(GitHub.Page.Size(rawValue: 20))
        let runs = try printed(.workflows(.runs(.init(repository: Self.slug, workflow: .file("census.yml"), size: size))))

        #expect(runs.method == .get)
        #expect(runs.target.reference == "/repos/rule-codes/github/actions/workflows/census.yml/runs?per_page=20&page=1")
    }

    @Test
    func `an owner's repositories are asked of the GraphQL API and read back from its body`() throws {
        let all = try printed(.owners(.repositories(.init(owner: "rule-codes"))))
        let open = try printed(.owners(.repositories(.init(owner: "coenttb", public: true, after: "Y3Vyc29y"))))

        #expect(all.method == .post)
        #expect(all.target.reference == "/graphql")
        #expect(text(all.content).contains(#""variables":{"owner":"rule-codes","after":null,"first":100,"privacy":null}"#))
        #expect(text(open.content).contains(#""variables":{"owner":"coenttb","after":"Y3Vyc29y","first":100,"privacy":"PUBLIC"}"#))
        #expect(try printed(.projects(.add(.init(project: "PVT_1", content: "I_1")))).target.reference == "/graphql")
    }

    @Test
    func `the authenticated user, a project item and the OAuth exchange have their own paths`() throws {
        let exchange = try printed(.oauth(.exchange(.init(client: "c", secret: "s", code: "x"))))

        #expect(try printed(.user(.profile(.init(.init())))).target.reference == "/user")
        #expect(try printed(.user(.emails(.init(.init())))).target.reference == "/user/emails")
        #expect(try printed(.user(.repositories(.init(type: .owner, page: .first)))).target.reference == "/user/repos?type=owner&page=1")
        #expect(try printed(.projects(.add(.init(project: "PVT_1", content: "I_1")))).target.reference == "/graphql")
        #expect(exchange.target.reference == "/login/oauth/access_token")
        #expect(exchange.headers[.init(unchecked: "Accept")].first?.text == "application/json")
        #expect(text(exchange.content) == #"{"client_id":"c","client_secret":"s","code":"x"}"#)
    }

    @Test
    func `the OAuth authorization address is built with every value escaped`() throws {
        let authorization = GitHub.OAuth.Authorization(
            client: "Iv1.abc",
            redirect: .init(unchecked: "https://rule.codes/callback"),
            scopes: ["read:user", "user:email"],
            state: "a b"
        )

        #expect(
            "\(try authorization.address)"
                == "https://github.com/login/oauth/authorize?client_id=Iv1.abc&redirect_uri=https%3A%2F%2Frule.codes%2Fcallback"
                + "&scope=read%3Auser%20user%3Aemail&state=a%20b"
        )
    }

    @Test
    func `the OAuth authorization address carries a PKCE challenge, and the exchange its verifier`() throws {
        let challenge = try IETF.RFC.`7636`.Code.Challenge("E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM", method: .s256)
        let authorization = GitHub.OAuth.Authorization(
            client: "Iv1.abc",
            redirect: .init(unchecked: "https://rule.codes/callback"),
            scopes: ["user:email"],
            state: "s",
            challenge: challenge
        )
        let exchange = try printed(.oauth(.exchange(.init(client: "c", secret: "s", code: "x", verifier: "the-verifier"))))

        #expect(
            "\(try authorization.address)".hasSuffix("&state=s&code_challenge=E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM&code_challenge_method=S256")
        )
        #expect(text(exchange.content) == #"{"client_id":"c","client_secret":"s","code":"x","code_verifier":"the-verifier"}"#)
    }
}

extension GitHub.API.Test.Integration {
    static let slug = GitHub.Repository.Slug(owner: "rule-codes", name: "github")

    static func response(_ status: IETF.RFC.`9110`.Status, _ body: String, headers: [(String, String)] = []) -> HTTP.Router.Response {
        var response = HTTP.Router.Response(status: status)
        for (name, value) in headers {
            response.headers.append(IETF.RFC.`9110`.Field(name: .init(unchecked: name), value: .init(unchecked: value)))
        }
        response.content = Array(body.utf8).map(Byte.init(bitPattern:))
        return response
    }

    static func repository(_ id: Int, _ name: String) -> String {
        #"{"id":\#(id),"name":"\#(name)","archived":false,"disabled":false,"fork":false,"visibility":"public"}"#
    }

    static let pages: @Sendable (HTTP.Router.Request) async -> HTTP.Router.Response = { request in
        switch request.target.reference {
        case "/orgs/rule-codes/repos?type=all&per_page=2&page=1":
            response(
                .ok,
                "[\(repository(1, "a")),\(repository(2, "b"))]",
                headers: [("Link", #"<https://api.github.com/organizations/1/repos?type=all&per_page=2&page=2>; rel="next""#)]
            )

        case "/orgs/rule-codes/repos?type=all&per_page=2&page=2":
            response(.ok, "[\(repository(2, "b")),\(repository(3, "c"))]")

        default:
            response(.notFound, #"{"message":"Not Found","documentation_url":"https://docs.github.com"}"#)
        }
    }

    @Test
    func `the root built over a fake reads each answer with the output's coder`() async throws {
        let github = GitHub.API(sending: { _ in
            Self.response(.ok, #"{"name":"main","commit":{"sha":"abc","commit":{"tree":{"sha":"def"}}}}"#)
        })

        #expect(try await github.branches.head(Self.slug, name: "main") == GitHub.Branch.Head(name: "main", commit: "abc", tree: "def"))
    }

    @Test
    func `a refusal keeps GitHub's message and the status`() async {
        let github = GitHub.API(sending: Self.pages)

        await #expect(throws: GitHub.Failure.refused(.init(message: "Not Found", documentation: "https://docs.github.com"), .notFound)) {
            try await github.repositories.metadata(Self.slug)
        }
    }

    @Test
    func `a workflow's runs are read from their member`() async throws {
        let github = GitHub.API(sending: { _ in
            Self.response(.ok, #"{"total_count":2,"workflow_runs":[{"id":1,"status":"queued"},{"id":2,"status":"completed","conclusion":"success"}]}"#)
        })
        let runs = try await github.workflows.runs(.init(repository: Self.slug, workflow: .file("census.yml")))

        #expect(runs.items.map(\.id.underlying) == [1, 2])
        #expect(runs.items.map(\.status) == [.queued, .completed])
    }

    @Test
    func `an owner's page holds its kind, its count, its repositories and the next cursor`() async throws {
        let github = GitHub.API(sending: { _ in
            Self.response(
                .ok,
                #"{"data":{"repositoryOwner":{"__typename":"Organization","repositories":{"totalCount":3,"pageInfo":{"hasNextPage":true,"endCursor":"c2"},"#
                    + #""nodes":[{"name":"a","visibility":"PUBLIC","isArchived":false,"isEmpty":false,"description":"A"},{"name":"b","visibility":"PRIVATE","isArchived":true,"isEmpty":true,"description":null}]}}}}"#
            )
        })
        let request = GitHub.Owner.Repositories(owner: "rule-codes")
        let page = try await github.owners.repositories(request)

        #expect(page.kind == .organization)
        #expect(page.total == 3)
        #expect(
            page.entries == [
                .init(name: "a", visibility: .public, archived: false, description: "A"),
                .init(name: "b", visibility: .private, archived: true, empty: true, description: nil),
            ]
        )
        #expect(request.next(after: page) == GitHub.Owner.Repositories(owner: "rule-codes", after: "c2"))
    }

    @Test
    func `an owner GitHub does not know is a page without a kind, and a query error is a failure`() async throws {
        let unknown = GitHub.API(sending: { _ in Self.response(.ok, #"{"data":{"repositoryOwner":null}}"#) })
        let failing = GitHub.API(sending: { _ in Self.response(.ok, #"{"errors":[{"type":"FORBIDDEN","message":"No."}]}"#) })

        #expect(try await unknown.owners.repositories(.init(owner: "nobody")).kind == nil)
        await #expect(throws: GitHub.Failure.query([.init(message: "No.", type: "FORBIDDEN")])) {
            try await failing.owners.repositories(.init(owner: "nobody"))
        }
    }

    @Test
    func `the walk reads the next page from the Link header`() async throws {
        let github = GitHub.API(sending: Self.pages)
        let limit = try #require(Operation.Walk.Limit(pages: 10, items: 100))
        let first = GitHub.Organization.Repositories(organization: "rule-codes", type: .all, page: .first, size: try #require(.init(rawValue: 2)))
        let repositories = try await GitHub.Organizations.Repositories.walk(on: github.organizations, from: first, limit: limit)

        #expect(repositories.map(\.name.underlying) == ["a", "b", "b", "c"])
    }

    @Test
    func `the traversal keeps the first of each duplicate`() async throws {
        let github = GitHub.API(sending: Self.pages)
        let limit = try #require(Operation.Walk.Limit(pages: 10, items: 100))
        let first = GitHub.Organization.Repositories(organization: "rule-codes", type: .all, page: .first, size: try #require(.init(rawValue: 2)))
        let repositories = try await GitHub.Traversal.walk(
            github.organizations,
            GitHub.Organizations.Repositories.self,
            from: first,
            limit: limit,
            duplicate: .first
        )

        #expect(repositories.map(\.name.underlying) == ["a", "b", "c"])
    }

    @Test
    func `an OAuth error that GitHub answers with 200 is a denial`() async {
        let github = GitHub.API(sending: { _ in
            Self.response(.ok, #"{"error":"bad_verification_code","error_description":"The code passed is incorrect or expired."}"#)
        })

        await #expect(throws: GitHub.Failure.forbidden(.init(error: "bad_verification_code", detail: "The code passed is incorrect or expired.", uri: nil))) {
            try await github.oauth.exchange(.init(client: "c", secret: "s", code: "x"))
        }
    }

    @Test
    func `a GraphQL error is a refused query`() async {
        let github = GitHub.API(sending: { _ in
            Self.response(.ok, #"{"data":null,"errors":[{"type":"FORBIDDEN","message":"no access"}]}"#)
        })

        await #expect(throws: GitHub.Failure.query([.init(message: "no access", type: "FORBIDDEN")])) {
            try await github.projects.add(.init(project: "PVT_1", content: "I_1"))
        }
    }

    @Test
    func `a moved log is answered with its location`() async throws {
        let github = GitHub.API(sending: { _ in
            Self.response(.found, "", headers: [("Location", "https://logs.example.com/9")])
        })

        #expect(try await github.workflows.log(Self.slug, job: 9) == .moved(.init(unchecked: "https://logs.example.com/9")))
    }
}

func text(_ bytes: [Byte]?) -> String {
    String(decoding: (bytes ?? []).map(\.bitPattern), as: UTF8.self)
}
