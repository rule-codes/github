public import IETF_RFC_3986

extension GitHub.OAuth {
    // UNFROZEN: an OAuth request that may gain parameters, such as a PKCE challenge.
    public struct Authorization: Equatable, Hashable, Sendable {
        public let client: String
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
