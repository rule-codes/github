extension GitHub.User.Repositories {
    // UNFROZEN: a client that gains operations.
    public struct Client: Sendable {
        public var page:
            @Sendable (GitHub.User.Repositories) async throws(Either<Async.Lifecycle.Error, GitHub.Page.Error>) ->
                GitHub.Traversal.Page<GitHub.User.Repositories, GitHub.Repository.Metadata>

        public init(
            page:
                @escaping @Sendable (GitHub.User.Repositories) async throws(Either<
                    Async.Lifecycle.Error, GitHub.Page.Error
                >) -> GitHub.Traversal.Page<GitHub.User.Repositories, GitHub.Repository.Metadata>
        ) {
            self.page = page
        }
    }
}

extension GitHub.User.Repositories.Client {
    public func all(
        _ request: GitHub.User.Repositories,
        limit: GitHub.Traversal.Limit
    ) async throws(Either<Async.Lifecycle.Error, GitHub.Traversal.Error>) -> [GitHub.Repository.Metadata] {
        try await GitHub.Traversal.walk(from: request, limit: limit, page: self.page) { repository, repositories in
            repositories.append(repository)
        }
    }
}
