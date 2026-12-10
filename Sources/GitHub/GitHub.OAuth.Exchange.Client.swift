extension GitHub.OAuth.Exchange {
    @frozen public struct Client<Failure: Swift.Error>: Sendable {
        public var exchange: @Sendable (GitHub.OAuth.Exchange) async throws(Failure) -> GitHub.OAuth.Token

        public init(exchange: @escaping @Sendable (GitHub.OAuth.Exchange) async throws(Failure) -> GitHub.OAuth.Token) {
            self.exchange = exchange
        }
    }
}
