extension GitHub.Repository.Stargazers {
    public struct Client: Sendable {
        public var page:
            @Sendable (GitHub.Repository.Stargazers) async throws(Either<Async.Lifecycle.Error, GitHub.Page.Error>) ->
                GitHub.Traversal.Page<GitHub.Repository.Stargazers, GitHub.Repository.Stargazer>

        public init(
            page:
                @escaping @Sendable (GitHub.Repository.Stargazers) async throws(Either<
                    Async.Lifecycle.Error, GitHub.Page.Error
                >) -> GitHub.Traversal.Page<GitHub.Repository.Stargazers, GitHub.Repository.Stargazer>
        ) {
            self.page = page
        }
    }
}

extension GitHub.Repository.Stargazers.Client {
    /// Every stargazer from `request`'s page on, in the order GitHub sends them.
    public func all(
        _ request: GitHub.Repository.Stargazers,
        limit: GitHub.Traversal.Limit
    ) async throws(Either<Async.Lifecycle.Error, GitHub.Traversal.Error>) -> [GitHub.Repository.Stargazer] {
        try await GitHub.Traversal.walk(from: request, limit: limit, page: self.page) { stargazer, stargazers in
            stargazers.append(stargazer)
        }
    }
}
