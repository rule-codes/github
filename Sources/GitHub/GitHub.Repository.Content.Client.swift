extension GitHub.Repository.Content {
    public struct Client<Failure: Swift.Error>: Sendable {
        /// What the path names, or `nil` when the repository has nothing there.
        public var get: @Sendable (GitHub.Repository.Content) async throws(Failure) -> GitHub.Repository.Entry?

        public init(
            get: @escaping @Sendable (GitHub.Repository.Content) async throws(Failure) -> GitHub.Repository.Entry?
        ) {
            self.get = get
        }
    }
}
