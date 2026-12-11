extension GitHub.OAuth.Exchange {
    // UNFROZEN: a client that gains operations.
    public struct Client<Failure: Swift.Error>: Sendable {
        public var exchange: @Sendable (GitHub.OAuth.Exchange) async throws(Failure) -> GitHub.OAuth.Token

        public init(exchange: @escaping @Sendable (GitHub.OAuth.Exchange) async throws(Failure) -> GitHub.OAuth.Token) {
            self.exchange = exchange
        }
    }
}
