extension GitHub.Branch {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Comparison: Equatable, Hashable, Sendable {
        public let ahead: Int
        public let behind: Int

        public init(ahead: Int, behind: Int) {
            self.ahead = ahead
            self.behind = behind
        }
    }
}
