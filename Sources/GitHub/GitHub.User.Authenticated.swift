extension GitHub.User {
    /// The user an OAuth access token authenticates, as a request names them.
    public struct Authenticated: Equatable, Hashable, Sendable {
        public let token: String

        public init(token: String) {
            self.token = token
        }
    }
}
