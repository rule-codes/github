import IETF_RFC_3339
import IETF_RFC_3986
import Tagged
import Testing

@testable import GitHub

enum `GitHub.Repository.Metadata Tests` {}

extension `GitHub.Repository.Metadata Tests` {
    @Suite("`GitHub.Repository.Metadata Tests`.Unit")
    struct Unit {
        @Test
        func `Metadata retains provider vocabulary without Foundation conversion`() throws(IETF.RFC.`3986`.Error) {
            let owner = GitHub.Owner.Summary(
                id: .init(1),
                login: .init("swiftlang"),
                node: "MDEyOk9yZ2FuaXphdGlvbjE=",
                avatar: try IETF.RFC.`3986`.URI("https://avatars.githubusercontent.com/u/1"),
                gravatar: "",
                url: try IETF.RFC.`3986`.URI("https://api.github.com/users/swiftlang"),
                html: try IETF.RFC.`3986`.URI("https://github.com/swiftlang"),
                type: "Organization",
                isSiteAdmin: false
            )
            let created: IETF.RFC.`3339`.DateTime
            do throws(IETF.RFC.`3339`.DateTime.Error) {
                created = try IETF.RFC.`3339`.DateTime("2026-07-22T10:00:00Z")
            } catch {
                Issue.record("invalid RFC 3339 fixture: \(error)")
                return
            }
            let metadata = GitHub.Repository.Metadata(
                id: .init(2),
                node: "R_kgDO",
                name: .init("swift"),
                slug: .init(owner: .init("swiftlang"), name: .init("swift")),
                owner: owner,
                html: try IETF.RFC.`3986`.URI("https://github.com/swiftlang/swift"),
                url: try IETF.RFC.`3986`.URI("https://api.github.com/repos/swiftlang/swift"),
                homepage: nil,
                description: "The Swift Programming Language",
                isPrivate: false,
                isFork: false,
                isArchived: false,
                isDisabled: false,
                isTemplate: false,
                hasIssues: true,
                hasProjects: true,
                hasDownloads: true,
                hasWiki: true,
                hasPages: false,
                isForkable: true,
                language: "C++",
                visibility: .public,
                branch: "main",
                topics: ["swift"],
                license: nil,
                stargazers: 1,
                forks: 2,
                issues: 3,
                watchers: 4,
                size: 5,
                created: created,
                updated: created,
                pushed: nil
            )

            #expect(metadata.owner.login == .init("swiftlang"))
            #expect(metadata.created == created)
            #expect(metadata.size == UInt64(5))
            #expect(metadata.visibility == .public)
        }

        @Test
        func `Repository lookup preserves its typed failure`() async {
            let client = GitHub.Repository.Metadata.Client<GitHub.Repository.Fixture.Failure> {
                (slug: GitHub.Repository.Slug) async throws(GitHub.Repository.Fixture.Failure) -> GitHub.Repository.Metadata in
                #expect(slug.owner == .init("swiftlang"))
                #expect(slug.name == .init("swift"))
                throw .expected
            }

            await #expect(throws: GitHub.Repository.Fixture.Failure.expected) {
                try await client.get(.init(owner: .init("swiftlang"), name: .init("swift")))
            }
        }
    }
}
