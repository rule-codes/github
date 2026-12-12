extension GitHub.Issue {
    @frozen public struct Note: Hashable, Sendable {
        public let body: String

        public init(body: String) {
            self.body = body
        }
    }
}
