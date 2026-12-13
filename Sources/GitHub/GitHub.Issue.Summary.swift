public import Tagged

extension GitHub.Issue {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Summary: Equatable, Hashable, Sendable {
        public let number: GitHub.Issue.Number
        public let nodeID: String
        public let title: String
        public let state: GitHub.Issue.State

        public init(number: GitHub.Issue.Number, nodeID: String, title: String, state: GitHub.Issue.State) {
            self.number = number
            self.nodeID = nodeID
            self.title = title
            self.state = state
        }
    }
}
