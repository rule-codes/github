extension GitHub.Project {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Item: Equatable, Hashable, Sendable {
        public let id: String

        public init(id: String) {
            self.id = id
        }
    }
}
