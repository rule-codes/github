extension GitHub.Workflow.Run.Jobs {
    // UNFROZEN: a client that gains operations.
    public struct Client: Sendable {
        public var page:
            @Sendable (GitHub.Workflow.Run.Jobs) async throws(Either<Async.Lifecycle.Error, GitHub.Page.Error>) ->
                GitHub.Traversal.Page<GitHub.Workflow.Run.Jobs, GitHub.Workflow.Run.Job>

        public init(
            page:
                @escaping @Sendable (GitHub.Workflow.Run.Jobs) async throws(Either<
                    Async.Lifecycle.Error, GitHub.Page.Error
                >) -> GitHub.Traversal.Page<GitHub.Workflow.Run.Jobs, GitHub.Workflow.Run.Job>
        ) {
            self.page = page
        }
    }
}

extension GitHub.Workflow.Run.Jobs.Client {
    public func all(
        _ request: GitHub.Workflow.Run.Jobs,
        limit: GitHub.Traversal.Limit
    ) async throws(Either<Async.Lifecycle.Error, GitHub.Traversal.Error>) -> [GitHub.Workflow.Run.Job] {
        try await GitHub.Traversal.walk(from: request, limit: limit, page: self.page) { job, jobs in
            jobs.append(job)
        }
    }
}
