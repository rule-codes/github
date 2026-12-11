extension GitHub.Project {
    // UNFROZEN: a client that gains operations.
    public struct Client: Sendable {
        public var add: @Sendable (AddItem) async throws(Either<Async.Lifecycle.Error, Error>) -> Item

        public init(
            add: @escaping @Sendable (AddItem) async throws(Either<Async.Lifecycle.Error, Error>) -> Item
        ) {
            self.add = add
        }
    }
}
