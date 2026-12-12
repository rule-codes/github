extension GitHub.Page {
    @frozen public struct Link: Hashable, Sendable {
        public let number: GitHub.Page.Number
        public let size: GitHub.Page.Size?

        public init(number: GitHub.Page.Number, size: GitHub.Page.Size? = nil) {
            self.number = number
            self.size = size
        }
    }
}
