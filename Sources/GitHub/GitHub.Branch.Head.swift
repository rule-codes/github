extension GitHub.Branch {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Head: Equatable, Hashable, Sendable {
        public let name: Name
        public let commit: String
        public let tree: String

        public init(name: Name, commit: String, tree: String) {
            self.name = name
            self.commit = commit
            self.tree = tree
        }
    }
}
