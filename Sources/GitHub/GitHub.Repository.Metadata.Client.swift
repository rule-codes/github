extension GitHub.Repository.Metadata {
    // UNFROZEN: a client that gains operations.
    public struct Client<Failure: Swift.Error>: Sendable {
        public var get: @Sendable (GitHub.Repository.Slug) async throws(Failure) -> GitHub.Repository.Metadata

        public init(
            get: @escaping @Sendable (GitHub.Repository.Slug) async throws(Failure) -> GitHub.Repository.Metadata
        ) {
            self.get = get
        }
    }
}
