extension GitHub.Traffic {
    @frozen public struct Clones: Equatable, Hashable, Sendable {
        public let count: UInt64
        public let uniques: UInt64
        public let clones: [GitHub.Traffic.Sample]

        public init(count: UInt64, uniques: UInt64, clones: [GitHub.Traffic.Sample]) {
            self.count = count
            self.uniques = uniques
            self.clones = clones
        }
    }
}
