extension GitHub.Workflow.Run {
    /// A request for one page of the jobs of a workflow run, its latest attempt:
    /// `GET /repos/{owner}/{repo}/actions/runs/{run_id}/jobs`.
    public struct Jobs: Equatable, Hashable, Sendable {
        public let repository: GitHub.Repository.Slug
        public let run: GitHub.Workflow.Run.ID
        public let page: GitHub.Page.Number
        public let size: GitHub.Page.Size

        public init(
            repository: GitHub.Repository.Slug,
            run: GitHub.Workflow.Run.ID,
            page: GitHub.Page.Number = .first,
            size: GitHub.Page.Size = .maximum
        ) {
            self.repository = repository
            self.run = run
            self.page = page
            self.size = size
        }
    }
}
