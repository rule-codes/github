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

        // UNFROZEN: a GitHub API request; more of its parameters may be sent.
        public struct Create: Equatable, Hashable, Sendable {
            public let repository: GitHub.Repository.Slug
            public let title: String
            public let body: String
            public let labels: [String]

            public init(
                repository: GitHub.Repository.Slug,
                title: String,
                body: String,
                labels: [String] = []
            ) {
                self.repository = repository
                self.title = title
                self.body = body
                self.labels = labels
            }
        }

        // UNFROZEN: a GitHub API request; more of its parameters may be sent.
        public struct Comment: Equatable, Hashable, Sendable {
            public let repository: GitHub.Repository.Slug
            public let number: Int
            public let body: String

            public init(repository: GitHub.Repository.Slug, number: Int, body: String) {
                self.repository = repository
                self.number = number
                self.body = body
            }
        }

        // UNFROZEN: a GitHub API request; more of its parameters may be sent.
        public struct Update: Equatable, Hashable, Sendable {
            public let repository: GitHub.Repository.Slug
            public let number: Int
            public let state: State

            public init(repository: GitHub.Repository.Slug, number: Int, state: State) {
                self.repository = repository
                self.number = number
                self.state = state
            }
        }
    }
}
