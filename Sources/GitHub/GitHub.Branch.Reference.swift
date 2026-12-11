extension GitHub.Branch {
    // UNFROZEN: a GitHub API request; more of its parameters may be sent.
    public struct Reference: Equatable, Hashable, Sendable {
        public let repository: GitHub.Repository.Slug
        public let name: Name

        public init(repository: GitHub.Repository.Slug, name: Name) {
            self.repository = repository
            self.name = name
        }
    }
}
