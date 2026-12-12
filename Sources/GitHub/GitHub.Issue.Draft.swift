extension GitHub.Issue {
    @frozen public struct Draft: Hashable, Sendable {
        public let title: String
        public let body: String
        public let labels: [String]

        public init(title: String, body: String, labels: [String] = []) {
            self.title = title
            self.body = body
            self.labels = labels
        }
    }
}
