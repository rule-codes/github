public import IETF_RFC_3339

extension GitHub.Traffic {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Sample: Equatable, Hashable, Sendable {
        public let timestamp: IETF.RFC.`3339`.DateTime
        public let count: UInt64
        public let uniques: UInt64

        public init(timestamp: IETF.RFC.`3339`.DateTime, count: UInt64, uniques: UInt64) {
            self.timestamp = timestamp
            self.count = count
            self.uniques = uniques
        }
    }
}
