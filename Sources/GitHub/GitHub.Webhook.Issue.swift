extension GitHub.Webhook {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Issue: Equatable, Hashable, Sendable {
        public let action: String
        public let repository: GitHub.Repository.Slug
        public let node: String
        public let number: UInt64

        public init(action: String, repository: GitHub.Repository.Slug, node: String, number: UInt64) {
            self.action = action
            self.repository = repository
            self.node = node
            self.number = number
        }
    }
}
