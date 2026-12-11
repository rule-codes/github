extension GitHub.Repository.Content {
    // UNFROZEN: a client that gains operations.
    public struct Client<Failure: Swift.Error>: Sendable {
        public var get: @Sendable (GitHub.Repository.Content) async throws(Failure) -> GitHub.Repository.Entry?

        public init(
            get: @escaping @Sendable (GitHub.Repository.Content) async throws(Failure) -> GitHub.Repository.Entry?
        ) {
            self.get = get
        }
    }
}
