extension GitHub {
    /// GitHub Projects v2 GraphQL operations (e.g. `addProjectV2ItemById`).
    public enum Project {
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

        public struct Item: Equatable, Hashable, Sendable {
            public let id: String

            public init(id: String) {
                self.id = id
            }
        }

        public enum Error: Swift.Error, Equatable, Hashable, Sendable {
            case forbidden(String)
            case graphql(String)
            case transport(String)
        }
    }
}
