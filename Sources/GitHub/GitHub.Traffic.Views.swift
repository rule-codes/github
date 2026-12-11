extension GitHub.Traffic {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Views: Equatable, Hashable, Sendable {
        public let count: UInt64
        public let uniques: UInt64
        public let views: [GitHub.Traffic.Sample]

        public init(count: UInt64, uniques: UInt64, views: [GitHub.Traffic.Sample]) {
            self.count = count
            self.uniques = uniques
            self.views = views
        }
    }
}
