import IETF_RFC_3339
import IETF_RFC_3986
import Tagged
import Testing

@testable import GitHub

enum `GitHub.Repository.Stargazers Tests` {
    typealias Client = GitHub.Repository.Stargazers.Client
    typealias Fixture = GitHub.Repository.Stargazers.Fixture
    typealias Page = GitHub.Traversal.Page<GitHub.Repository.Stargazers, GitHub.Repository.Stargazer>
    typealias Stargazers = GitHub.Repository.Stargazers
    typealias Stargazer = GitHub.Repository.Stargazer
}

extension `GitHub.Repository.Stargazers Tests` {
    @Suite("`GitHub.Repository.Stargazers Tests`.Unit")
    struct Unit {
        @Test
        func `Stargazers preserve login and starred-at wire semantics`() throws(IETF.RFC.`3986`.Error) {
            let user = GitHub.User.Summary(
                id: .init(42),
                login: .init("octocat"),
                node: "MDQ6VXNlcjE=",
                avatar: try IETF.RFC.`3986`.URI("https://avatars.githubusercontent.com/u/1"),
                gravatar: "",
                url: try IETF.RFC.`3986`.URI("https://api.github.com/users/octocat"),
                html: try IETF.RFC.`3986`.URI("https://github.com/octocat"),
                type: "User",
                isSiteAdmin: false
            )
            let starred: IETF.RFC.`3339`.DateTime
            do throws(IETF.RFC.`3339`.DateTime.Error) {
                starred = try IETF.RFC.`3339`.DateTime("2026-07-22T10:00:00Z")
            } catch {
                Issue.record("invalid RFC 3339 fixture: \(error)")
                return
            }
            let page = Page(elements: [Stargazer(user: user, starred: starred)], next: nil)

            #expect(page.elements.first?.user.login == .init("octocat"))
            #expect(page.elements.first?.starred == starred)
        }

        @Test
        func `Pagination uses the shared bounded GitHub page vocabulary`() {
            let request = Stargazers(
                owner: .init("swiftlang"),
                repository: .init("swift"),
                page: .first,
                size: .maximum
            )

            #expect(request.page?.rawValue == 1)
            #expect(request.size?.rawValue == 100)
        }

        @Test
        func `Traversal follows stargazer pages`() async throws {
            guard let second = GitHub.Page.Number(rawValue: 2) else {
                Issue.record("invalid page fixture")
                return
            }
            let owner = GitHub.Owner.Login("swiftlang")
            let repository = GitHub.Repository.Name("swift")
            let client = Client {
                (request: Stargazers) async throws(Either<Async.Lifecycle.Error, GitHub.Page.Error>) -> Page in
                switch request.page?.rawValue {
                case 1:
                    return .init(
                        elements: [],
                        next: .init(owner: owner, repository: repository, page: second, size: .maximum)
                    )

                case 2:
                    return .init(elements: [], next: nil)

                default:
                    throw .right(.transport)
                }
            }

            let first = Stargazers(owner: owner, repository: repository, page: .first, size: .maximum)
            let stargazers = try await client.all(first, limit: try self.limit(pages: 2, items: 1))
            #expect(stargazers.isEmpty)
        }

        @Test
        func `Traversal reports typed client, cycle, page, and cancellation failures`() async {
            let request = Stargazers(
                owner: .init("swiftlang"),
                repository: .init("swift"),
                page: .first,
                size: .maximum
            )
            let failing = Client {
                (_: Stargazers) async throws(Either<Async.Lifecycle.Error, GitHub.Page.Error>) -> Page in
                throw .right(.transport)
            }
            await #expect(throws: Either<Async.Lifecycle.Error, GitHub.Traversal.Error>.right(.page(.transport))) {
                try await failing.all(request, limit: try limit(pages: 1, items: 1))
            }

            let cycling = Client {
                (_: Stargazers) async throws(Either<Async.Lifecycle.Error, GitHub.Page.Error>) -> Page in
                .init(elements: [], next: request)
            }
            await #expect(throws: Either<Async.Lifecycle.Error, GitHub.Traversal.Error>.right(.cycle)) {
                try await cycling.all(request, limit: try limit(pages: 2, items: 1))
            }
            await #expect(throws: Either<Async.Lifecycle.Error, GitHub.Traversal.Error>.right(.pages)) {
                try await cycling.all(request, limit: try limit(pages: 1, items: 1))
            }

            let task = Task {
                try await cycling.all(request, limit: try limit(pages: 2, items: 1))
            }
            task.cancel()
            await #expect(throws: Either<Async.Lifecycle.Error, GitHub.Traversal.Error>.left(.cancelled)) {
                try await task.value
            }
        }

        private func limit(pages: UInt, items: UInt) throws(Fixture.Failure) -> GitHub.Traversal.Limit {
            guard let limit = GitHub.Traversal.Limit(pages: pages, items: items) else { throw .unexpected }
            return limit
        }
    }
}
