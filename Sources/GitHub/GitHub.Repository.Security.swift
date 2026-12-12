extension GitHub.Repository {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Security: Equatable, Hashable, Sendable {
        public let isScanning: Bool

        public init(isScanning: Bool) {
            self.isScanning = isScanning
        }
    }
}
