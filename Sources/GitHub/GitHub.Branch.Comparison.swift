public import Cardinal

extension GitHub.Branch {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Comparison: Equatable, Hashable, Sendable {
        public let ahead: Cardinal
        public let behind: Cardinal

        public init(ahead: Cardinal, behind: Cardinal) {
            self.ahead = ahead
            self.behind = behind
        }
    }
}
