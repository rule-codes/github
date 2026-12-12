public import Tagged

extension GitHub {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Commit: Equatable, Hashable, Sendable {
        public let sha: String
        public let parents: [String]

        public init(sha: String, parents: [String]) {
            self.sha = sha
            self.parents = parents
        }
    }
}

extension GitHub.Commit {
    public typealias Reference = Tagged<GitHub.Commit, String>
}
