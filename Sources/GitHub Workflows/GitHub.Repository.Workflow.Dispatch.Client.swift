extension GitHub.Repository.Workflow.Dispatch {
    public struct Client: Sendable {
        public var dispatch: @Sendable (Request) async throws(Either<Async.Lifecycle.Error, Error>) -> Void

        public init(
            dispatch:
                @escaping @Sendable (Request) async throws(Either<
                    Async.Lifecycle.Error, Error
                >) -> Void
        ) {
            self.dispatch = dispatch
        }
    }
}
