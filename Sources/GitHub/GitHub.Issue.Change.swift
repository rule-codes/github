extension GitHub.Issue {
    @frozen public struct Change: Hashable, Sendable {
        public let state: GitHub.Issue.State

        public init(state: GitHub.Issue.State) {
            self.state = state
        }
    }
}
