extension GitHub.User {
    @frozen public struct Authenticated: Equatable, Hashable, Sendable {
        public let token: String

        public init(token: String) {
            self.token = token
        }
    }
}
