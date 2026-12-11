public import IETF_RFC_3986

extension GitHub.OAuth.Authorization {
    // UNFROZEN: a client that gains operations.
    public struct Client<Failure: Swift.Error>: Sendable {
        public var authorize: @Sendable (GitHub.OAuth.Authorization) throws(Failure) -> IETF.RFC.`3986`.URI

        public init(authorize: @escaping @Sendable (GitHub.OAuth.Authorization) throws(Failure) -> IETF.RFC.`3986`.URI) {
            self.authorize = authorize
        }
    }
}
