public import IETF_RFC_3986

extension GitHub.OAuth {
    /// Trading the code an authorization returned for an access token:
    /// `POST https://github.com/login/oauth/access_token`.
    public struct Exchange: Equatable, Hashable, Sendable {
        /// The OAuth app's client ID.
        public let client: String
        /// The OAuth app's client secret.
        public let secret: String
        public let code: String
        /// The redirect the authorization named, when it named one.
        public let redirect: IETF.RFC.`3986`.URI?

        public init(client: String, secret: String, code: String, redirect: IETF.RFC.`3986`.URI? = nil) {
            self.client = client
            self.secret = secret
            self.code = code
            self.redirect = redirect
        }
    }
}
