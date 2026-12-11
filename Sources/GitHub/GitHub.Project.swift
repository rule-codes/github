extension GitHub {
    public enum Project {
        // UNFROZEN: a GitHub API request; more of its parameters may be sent.
        public struct AddItem: Equatable, Hashable, Sendable {
            public let projectNodeID: String
            public let contentNodeID: String

            public init(projectNodeID: String, contentNodeID: String) {
                self.projectNodeID = projectNodeID
                self.contentNodeID = contentNodeID
            }

            public static let mutation: String = """
                mutation($projectId: ID!, $contentId: ID!) {
                  addProjectV2ItemById(input: { projectId: $projectId, contentId: $contentId }) {
                    item { id }
                  }
                }
                """
        }

        // UNFROZEN: a GitHub API record; more of its fields may be read.
        public struct Item: Equatable, Hashable, Sendable {
            public let id: String

            public init(id: String) {
                self.id = id
            }
        }

        // UNFROZEN: errors gain cases as the client grows.
        public enum Error: Swift.Error, Equatable, Hashable, Sendable {
            case forbidden(String)
            case graphql(String)
            case transport(String)
        }
    }
}
