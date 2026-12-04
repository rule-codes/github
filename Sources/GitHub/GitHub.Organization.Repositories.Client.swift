extension GitHub.Organization.Repositories {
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
    /// Every repository from `request`'s page on, with a repository that comes back twice handled as `duplicate`
    /// says, in `order`.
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
            switch duplicate {
            case .preserve:
                repositories.append(repository)

            case .first:
                guard positions[repository.id] == nil else { return }
                positions[repository.id] = repositories.endIndex
                repositories.append(repository)

            case .last:
                if let index = positions[repository.id] {
                    repositories[index] = repository
                } else {
                    positions[repository.id] = repositories.endIndex
                    repositories.append(repository)
                }

            case .reject:
                guard positions[repository.id] == nil else { throw .duplicate(repository.id) }
                positions[repository.id] = repositories.endIndex
                repositories.append(repository)
            }
        }
        return order(repositories)
    }
}
