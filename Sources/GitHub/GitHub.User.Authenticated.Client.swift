extension GitHub.User.Authenticated {
    // UNFROZEN: a client that gains operations.
    public struct Client<Failure: Swift.Error>: Sendable {
        public var profile: @Sendable (GitHub.User.Authenticated) async throws(Failure) -> GitHub.User.Profile
        public var emails: @Sendable (GitHub.User.Authenticated) async throws(Failure) -> [GitHub.User.Email]

        public init(
            profile: @escaping @Sendable (GitHub.User.Authenticated) async throws(Failure) -> GitHub.User.Profile,
            emails: @escaping @Sendable (GitHub.User.Authenticated) async throws(Failure) -> [GitHub.User.Email]
        ) {
            self.profile = profile
            self.emails = emails
        }
    }
}
