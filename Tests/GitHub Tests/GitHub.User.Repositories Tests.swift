import IETF_RFC_3339
import Tagged
import Testing

@testable import GitHub

enum `GitHub.User.Repositories Tests` {
    typealias Client = GitHub.User.Repositories.Client
    typealias Failure = GitHub.User.Fixture.Failure
    typealias Page = GitHub.Traversal.Page<GitHub.User.Repositories, GitHub.Repository.Metadata>
    typealias Repositories = GitHub.User.Repositories
}

extension `GitHub.User.Repositories Tests` {
    @Suite("`GitHub.User.Repositories Tests`.Unit")
    struct Unit {
        @Test
        func `Authenticated-user repository filters retain provider wire values`() throws(IETF.RFC.`3339`.DateTime.Error) {
            let since = try IETF.RFC.`3339`.DateTime("2026-07-01T00:00:00Z")
            let request = Repositories(
                visibility: .private,
                affiliation: "owner,collaborator",
                type: .owner,
                sort: .fullName,
                direction: .descending,
                page: .first,
                size: .maximum,
                since: since
            )

            #expect(request.visibility?.description == "private")
            #expect(request.type?.description == "owner")
            #expect(request.sort?.description == "full_name")
            #expect(request.direction?.description == "desc")
        }

        @Test
        func `Traversal follows authenticated-user repository pages`() async throws {
            guard let second = GitHub.Page.Number(rawValue: 2) else {
                Issue.record("invalid page fixture")
                return
            }
            let client = Client {
                (request: Repositories) async throws(Either<Async.Lifecycle.Error, GitHub.Page.Error>) -> Page in
                switch request.page?.rawValue {
                case 1:
                    return .init(elements: [], next: .init(page: second, size: .maximum))

                case 2:
                    return .init(elements: [], next: nil)

                default:
                    throw .right(.transport)
                }
            }

            let first = Repositories(page: .first, size: .maximum)
            let repositories = try await client.all(first, limit: try self.limit(pages: 2, items: 1))
            #expect(repositories.isEmpty)
        }

        @Test
        func `Traversal reports typed client, cycle, page, and cancellation failures`() async {
            let request = Repositories(page: .first, size: .maximum)
            let failing = Client {
                (_: Repositories) async throws(Either<Async.Lifecycle.Error, GitHub.Page.Error>) -> Page in
                throw .right(.transport)
            }
            await #expect(throws: Either<Async.Lifecycle.Error, GitHub.Traversal.Error>.right(.page(.transport))) {
                try await failing.all(request, limit: try limit(pages: 1, items: 1))
            }

            let cycling = Client {
                (_: Repositories) async throws(Either<Async.Lifecycle.Error, GitHub.Page.Error>) -> Page in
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

        private func limit(pages: UInt, items: UInt) throws(Failure) -> GitHub.Traversal.Limit {
            guard let limit = GitHub.Traversal.Limit(pages: pages, items: items) else { throw .unexpected }
            return limit
        }
    }
}
