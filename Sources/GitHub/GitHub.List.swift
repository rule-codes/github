extension GitHub {
    @frozen public struct List<Request: GitHub.Paged, Item: GitHub.Listed>: Hashable, Sendable {
        public var items: [Item]
        public var next: GitHub.Page.Link?

        public init(items: [Item], next: GitHub.Page.Link? = nil) {
            self.items = items
            self.next = next
        }
    }
}
