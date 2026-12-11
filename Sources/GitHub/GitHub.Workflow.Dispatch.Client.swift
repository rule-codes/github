extension GitHub.Workflow.Dispatch {
    // UNFROZEN: a client that gains operations.
    public struct Client: Sendable {
        public var dispatch: @Sendable (GitHub.Workflow.Dispatch) async throws(Either<Async.Lifecycle.Error, Error>) -> Void

        public init(
            dispatch:
                @escaping @Sendable (GitHub.Workflow.Dispatch) async throws(Either<
                    Async.Lifecycle.Error, Error
                >) -> Void
        ) {
            self.dispatch = dispatch
        }
    }
}
