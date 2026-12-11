extension GitHub.Branch {
    // UNFROZEN: a client that gains operations.
    public struct Client: Sendable {
        public var list: @Sendable (GitHub.Repository.Slug) async throws(Either<Async.Lifecycle.Error, Error>) -> [Summary]
        public var head: @Sendable (Reference) async throws(Either<Async.Lifecycle.Error, Error>) -> Head
        public var compare: @Sendable (Compare) async throws(Either<Async.Lifecycle.Error, Error>) -> Comparison
        public var delete: @Sendable (Reference) async throws(Either<Async.Lifecycle.Error, Error>) -> Void

        public init(
            list: @escaping @Sendable (GitHub.Repository.Slug) async throws(Either<Async.Lifecycle.Error, Error>) -> [Summary],
            head: @escaping @Sendable (Reference) async throws(Either<Async.Lifecycle.Error, Error>) -> Head,
            compare: @escaping @Sendable (Compare) async throws(Either<Async.Lifecycle.Error, Error>) -> Comparison,
            delete: @escaping @Sendable (Reference) async throws(Either<Async.Lifecycle.Error, Error>) -> Void
        ) {
            self.list = list
            self.head = head
            self.compare = compare
            self.delete = delete
        }
    }
}
