extension GitHub.Organization.Repositories {
    // UNFROZEN: a client that gains operations.
    public struct Client: Sendable {
        public var page:
            @Sendable (GitHub.Organization.Repositories) async throws(Either<
                Async.Lifecycle.Error, GitHub.Page.Error
            >) -> GitHub.Traversal.Page<GitHub.Organization.Repositories, GitHub.Repository.Summary>

        public init(
            page:
                @escaping @Sendable (GitHub.Organization.Repositories) async throws(Either<
                    Async.Lifecycle.Error, GitHub.Page.Error
                >) -> GitHub.Traversal.Page<GitHub.Organization.Repositories, GitHub.Repository.Summary>
        ) {
            self.page = page
        }
    }
}

extension GitHub.Organization.Repositories.Client {
    public func all(
        _ request: GitHub.Organization.Repositories,
        limit: GitHub.Traversal.Limit,
        duplicate: GitHub.Traversal.Duplicate,
        order: GitHub.Traversal.Order<GitHub.Repository.Summary>
    ) async throws(Either<Async.Lifecycle.Error, GitHub.Traversal.Error>) -> [GitHub.Repository.Summary] {
        var positions: [GitHub.Repository.ID: Int] = [:]
        let repositories = try await GitHub.Traversal.walk(from: request, limit: limit, page: self.page) {
            repository,
            repositories throws(GitHub.Traversal.Error) in
            if let repeated = GitHub.Traversal.absorb(repository, into: &repositories, positions: &positions, duplicate: duplicate) {
                throw .duplicate(repeated)
            }
        }
        return order(repositories)
    }
}
