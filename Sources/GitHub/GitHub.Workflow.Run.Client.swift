extension GitHub.Workflow.Run {
    // UNFROZEN: a client that gains operations.
    public struct Client: Sendable {
        public var summary: @Sendable (GitHub.Repository.Slug, GitHub.Workflow.Run.ID) async throws(Either<Async.Lifecycle.Error, Error>) -> Summary

        public init(
            summary: @escaping @Sendable (GitHub.Repository.Slug, GitHub.Workflow.Run.ID) async throws(Either<Async.Lifecycle.Error, Error>) -> Summary
        ) {
            self.summary = summary
        }
    }
}
