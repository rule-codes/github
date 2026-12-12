extension GitHub {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Ruleset: Equatable, Hashable, Sendable {
        public let id: UInt64
        public let name: String
        public let target: String
        public let enforcement: String

        public init(id: UInt64, name: String, target: String, enforcement: String) {
            self.id = id
            self.name = name
            self.target = target
            self.enforcement = enforcement
        }
    }
}
