extension GitHub.Repository {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Reporting: Equatable, Hashable, Sendable {
        public let isEnabled: Bool

        public init(isEnabled: Bool) {
            self.isEnabled = isEnabled
        }
    }
}
