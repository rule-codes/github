extension GitHub.Repository.Metadata {
    public struct Client<Failure: Swift.Error>: Sendable {
        /// The metadata of the repository the slug names: `GET /repos/{owner}/{repo}`.
        public var get: @Sendable (GitHub.Repository.Slug) async throws(Failure) -> GitHub.Repository.Metadata

        public init(
            get: @escaping @Sendable (GitHub.Repository.Slug) async throws(Failure) -> GitHub.Repository.Metadata
        ) {
            self.get = get
        }
    }
}
