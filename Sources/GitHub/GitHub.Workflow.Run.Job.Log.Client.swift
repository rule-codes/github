extension GitHub.Workflow.Run.Job.Log {
    // UNFROZEN: a client that gains operations.
    public struct Client: Sendable {
        public var text: @Sendable (GitHub.Workflow.Run.Job.Log) async throws(Either<Async.Lifecycle.Error, Error>) -> String

        public init(
            text:
                @escaping @Sendable (GitHub.Workflow.Run.Job.Log) async throws(Either<
                    Async.Lifecycle.Error, Error
                >) -> String
        ) {
            self.text = text
        }
    }
}
