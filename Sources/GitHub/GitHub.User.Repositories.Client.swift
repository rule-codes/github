extension GitHub.User.Repositories {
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
    /// Every repository from `request`'s page on, in the order GitHub sends them.
    public func all(
        _ request: GitHub.User.Repositories,
        limit: GitHub.Traversal.Limit
    ) async throws(Either<Async.Lifecycle.Error, GitHub.Traversal.Error>) -> [GitHub.Repository.Metadata] {
        try await GitHub.Traversal.walk(from: request, limit: limit, page: self.page) { repository, repositories in
            repositories.append(repository)
        }
    }
}
