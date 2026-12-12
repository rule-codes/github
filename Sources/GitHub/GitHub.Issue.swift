extension GitHub {
    public enum Issue {
        @frozen public enum State: String, Equatable, Hashable, Sendable {
            case open
            case closed
        }

        // UNFROZEN: a GitHub API record; more of its fields may be read.
        public struct Summary: Equatable, Hashable, Sendable {
            public let number: Int
            public let nodeID: String
            public let title: String
            public let state: State

            public init(number: Int, nodeID: String, title: String, state: State) {
                self.number = number
                self.nodeID = nodeID
                self.title = title
                self.state = state
            }
        }
    }
}
