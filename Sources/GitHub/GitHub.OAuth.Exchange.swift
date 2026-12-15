public import IETF_RFC_3986

extension GitHub.OAuth {
    // UNFROZEN: an OAuth request that may gain parameters.
    public struct Exchange: Equatable, Hashable, Sendable {
        public let client: String
        public let secret: String
        public let code: String
        public let redirect: IETF.RFC.`3986`.URI?
        public let verifier: String?

        public init(client: String, secret: String, code: String, redirect: IETF.RFC.`3986`.URI? = nil, verifier: String? = nil) {
            self.client = client
            self.secret = secret
            self.code = code
            self.redirect = redirect
            self.verifier = verifier
        }
    }
}
