extension GitHub.Workflow {
    // UNFROZEN: a GitHub API request; more of its parameters may be sent.
    public struct Runs: Equatable, Hashable, Sendable {
        public let repository: GitHub.Repository.Slug
        public let workflow: GitHub.Workflow.Identifier
        public let page: GitHub.Page.Number
        public let size: GitHub.Page.Size

        public init(
            repository: GitHub.Repository.Slug,
            workflow: GitHub.Workflow.Identifier,
            page: GitHub.Page.Number = .first,
            size: GitHub.Page.Size = .maximum
        ) {
            self.repository = repository
            self.workflow = workflow
            self.page = page
            self.size = size
        }
    }
}
