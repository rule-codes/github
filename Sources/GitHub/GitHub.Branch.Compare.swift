extension GitHub.Branch {
    // UNFROZEN: a GitHub API request; more of its parameters may be sent.
    public struct Compare: Equatable, Hashable, Sendable {
        public let repository: GitHub.Repository.Slug
        public let base: Name
        public let head: Name

        public init(repository: GitHub.Repository.Slug, base: Name, head: Name) {
            self.repository = repository
            self.base = base
            self.head = head
        }
    }
}
