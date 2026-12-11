extension GitHub.Issue {
    @frozen public struct Client: Sendable {
        public var open: @Sendable (Create) async throws(Either<Async.Lifecycle.Error, Error>) -> Summary
        public var comment: @Sendable (Comment) async throws(Either<Async.Lifecycle.Error, Error>) -> Void
        public var update: @Sendable (Update) async throws(Either<Async.Lifecycle.Error, Error>) -> Void
        /// The comments of an issue, oldest first, every page of them.
        public var comments: @Sendable (Comments) async throws(Either<Async.Lifecycle.Error, Error>) -> [Comments.Entry]

        public init(
            open: @escaping @Sendable (Create) async throws(Either<Async.Lifecycle.Error, Error>) -> Summary,
            comment: @escaping @Sendable (Comment) async throws(Either<Async.Lifecycle.Error, Error>) -> Void,
            update: @escaping @Sendable (Update) async throws(Either<Async.Lifecycle.Error, Error>) -> Void,
            comments: @escaping @Sendable (Comments) async throws(Either<Async.Lifecycle.Error, Error>) -> [Comments.Entry]
        ) {
            self.open = open
            self.comment = comment
            self.update = update
            self.comments = comments
        }
    }
}
