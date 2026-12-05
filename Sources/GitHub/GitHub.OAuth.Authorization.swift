public import IETF_RFC_3986

extension GitHub.OAuth {
    /// What the authorization page a user is sent to asks for: `GET https://github.com/login/oauth/authorize`.
    public struct Authorization: Equatable, Hashable, Sendable {
        /// The OAuth app's client ID.
        public let client: String
        /// Where GitHub sends the user back, with the code.
        public let redirect: IETF.RFC.`3986`.URI
        public let scopes: [String]
        public let state: String

        public init(client: String, redirect: IETF.RFC.`3986`.URI, scopes: [String], state: String) {
            self.client = client
            self.redirect = redirect
            self.scopes = scopes
            self.state = state
        }
    }
}
