extension GitHub.Ruleset {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Rule: Equatable, Hashable, Sendable {
        public let type: String
        public let ruleset: UInt64

        public init(type: String, ruleset: UInt64) {
            self.type = type
            self.ruleset = ruleset
        }
    }
}
