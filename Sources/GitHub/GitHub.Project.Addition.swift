extension GitHub.Project {
    // UNFROZEN: a GitHub API request; more of its parameters may be sent.
    public struct Addition: Equatable, Hashable, Sendable {
        public let project: String
        public let content: String

        public init(project: String, content: String) {
            self.project = project
            self.content = content
        }
    }
}

extension GitHub.Project.Addition {
    public static let mutation: String = """
        mutation($projectId: ID!, $contentId: ID!) {
          addProjectV2ItemById(input: { projectId: $projectId, contentId: $contentId }) {
            item { id }
          }
        }
        """
}
