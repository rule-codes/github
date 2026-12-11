extension GitHub.Workflow {
    // UNFROZEN: a GitHub API request; more of its parameters may be sent.
    public struct Dispatch: Equatable, Hashable, Sendable {
        public let repository: GitHub.Repository.Slug
        public let workflow: GitHub.Workflow.Identifier
        public let ref: String
        public let inputs: [String: String]

        public init(
            repository: GitHub.Repository.Slug,
            workflow: GitHub.Workflow.Identifier,
            ref: String,
            inputs: [String: String] = [:]
        ) {
            self.repository = repository
            self.workflow = workflow
            self.ref = ref
            self.inputs = inputs
        }
    }
}
