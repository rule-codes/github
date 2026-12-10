extension GitHub.Issue {
    @frozen public struct Client: Sendable {
        public var open: @Sendable (Create) async throws(Either<Async.Lifecycle.Error, Error>) -> Summary
        public var comment: @Sendable (Comment) async throws(Either<Async.Lifecycle.Error, Error>) -> Void
        public var update: @Sendable (Update) async throws(Either<Async.Lifecycle.Error, Error>) -> Void

        public init(
            open: @escaping @Sendable (Create) async throws(Either<Async.Lifecycle.Error, Error>) -> Summary,
            comment: @escaping @Sendable (Comment) async throws(Either<Async.Lifecycle.Error, Error>) -> Void,
            update: @escaping @Sendable (Update) async throws(Either<Async.Lifecycle.Error, Error>) -> Void
        ) {
            self.open = open
            self.comment = comment
            self.update = update
        }
    }
}
