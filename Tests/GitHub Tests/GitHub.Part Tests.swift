import Coder
import HTTP
import HTTP_Router
import IETF_RFC_3339
import IETF_RFC_9110
import Order
import Tagged
import Testing

@testable import GitHub

enum `GitHub.Part Tests` {}

extension `GitHub.Part Tests` {
    @Suite("`GitHub.Part Tests`.Unit")
    struct Unit {
        static func trip<Part: HTTP.Router.`Protocol`<Value>, Value: Equatable>(
            _ part: Part,
            _ value: Value,
            _ reference: String
        ) throws {
            var request = HTTP.Router.Request(method: .get, target: .asterisk)
            try part.serialize(value, into: &request)
            #expect(request.target.reference == reference)
            #expect(try part.parse(&request) == value)
        }

        static let slug = GitHub.Repository.Slug(owner: .init("rule-codes"), name: .init("http.router"))

        @Test
        func `Each part reads back the path it prints`() throws {
            try Self.trip(GitHub.Repository.Slug.Part(), Self.slug, "/rule-codes/http.router")
            try Self.trip(GitHub.Branch.Part(), GitHub.Branch.Name("feature/a_b"), "/feature/a_b")
            try Self.trip(GitHub.Commit.Part(), GitHub.Commit.Reference("heads/main"), "/heads/main")
            try Self.trip(
                GitHub.Repository.Path.Part(),
                try #require(GitHub.Repository.Path(segments: ["Sources", "a b.swift"])),
                "/Sources/a%20b.swift"
            )
            try Self.trip(GitHub.Workflow.Identifier.Part(), try #require(GitHub.Workflow.Identifier("ci.yml")), "/ci.yml")
            try Self.trip(
                GitHub.Branch.Compare.Part(),
                GitHub.Branch.Compare(repository: Self.slug, base: .init("main"), head: .init("feature/x")),
                "/rule-codes/http.router/compare/main...feature/x?per_page=1"
            )
        }

        @Test
        func `Each paged part reads back the path and query it prints`() throws {
            let page = try #require(GitHub.Page.Number(rawValue: 2))
            let size = try #require(GitHub.Page.Size(rawValue: 30))
            try Self.trip(
                GitHub.Branch.Page.Part(),
                GitHub.Branch.Page(repository: Self.slug, page: page, size: size),
                "/rule-codes/http.router/branches?per_page=30&page=2"
            )
            try Self.trip(
                GitHub.Issue.Comments.Part(),
                GitHub.Issue.Comments(
                    repository: Self.slug,
                    number: .init(7),
                    since: try IETF.RFC.`3339`.DateTime("2026-12-15T10:00:00Z"),
                    page: page,
                    size: size
                ),
                "/rule-codes/http.router/issues/7/comments?per_page=30&page=2&since=2026-12-15T10:00:00Z"
            )
            try Self.trip(
                GitHub.Organization.Repositories.Part(),
                GitHub.Organization.Repositories(organization: .init("rule-codes"), type: .sources, page: page, size: size),
                "/orgs/rule-codes/repos?type=sources&per_page=30&page=2"
            )
            try Self.trip(
                GitHub.Repository.Stargazers.Part(),
                GitHub.Repository.Stargazers(owner: .init("rule-codes"), repository: .init("http.router"), page: page, size: nil),
                "/rule-codes/http.router/stargazers?page=2"
            )
            try Self.trip(
                GitHub.Workflow.Run.Jobs.Part(),
                GitHub.Workflow.Run.Jobs(repository: Self.slug, run: .init(42), page: page, size: size),
                "/rule-codes/http.router/actions/runs/42/jobs?per_page=30&page=2"
            )
            try Self.trip(
                GitHub.Workflow.Runs.Part(),
                GitHub.Workflow.Runs(
                    repository: Self.slug,
                    workflow: try #require(GitHub.Workflow.Identifier("ci.yml")),
                    page: page,
                    size: size
                ),
                "/rule-codes/http.router/actions/workflows/ci.yml/runs?per_page=30&page=2"
            )
            try Self.trip(
                GitHub.Repository.Runs.Part(),
                GitHub.Repository.Runs(repository: Self.slug, branch: "main", page: page, size: size),
                "/rule-codes/http.router/actions/runs?branch=main&per_page=30&page=2"
            )
            try Self.trip(
                GitHub.User.Repositories.Part(),
                GitHub.User.Repositories(
                    visibility: .private,
                    affiliation: "owner,collaborator",
                    sort: .fullName,
                    direction: .descending,
                    page: page,
                    before: try IETF.RFC.`3339`.DateTime("2026-12-15T10:00:00Z")
                ),
                "/user/repos?visibility=private&affiliation=owner,collaborator&sort=full_name&direction=desc&page=2&before=2026-12-15T10:00:00Z"
            )
        }

        @Test
        func `A part refuses to print what it could not read back`() {
            var request = HTTP.Router.Request(method: .get, target: .asterisk)
            #expect(throws: HTTP.Router.Error.unprintable) {
                try GitHub.Repository.Slug.Part().serialize(
                    GitHub.Repository.Slug(owner: .init("rule.codes"), name: .init("x")),
                    into: &request
                )
            }
            #expect(throws: HTTP.Router.Error.unprintable) {
                try GitHub.Branch.Part().serialize(GitHub.Branch.Name("a//b"), into: &request)
            }
            #expect(throws: HTTP.Router.Error.unprintable) {
                try GitHub.User.Repositories.Part().serialize(GitHub.User.Repositories(affiliation: "Owner"), into: &request)
            }
        }
    }
}
