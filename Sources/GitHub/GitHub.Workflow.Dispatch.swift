extension GitHub.Workflow {
    /// A request to start a run of a workflow that has the `workflow_dispatch` trigger.
    public struct Dispatch: Equatable, Hashable, Sendable {
        public let repository: GitHub.Repository.Slug
        public let workflow: GitHub.Workflow.Identifier
        /// The branch or tag the run uses, such as `main` or `v1.0.0`.
        public let ref: String
        /// The workflow's `workflow_dispatch` inputs by name. GitHub takes at most 25.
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
