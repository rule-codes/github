extension GitHub {
    @frozen public struct Items<Item: GitHub.Listed>: Hashable, Sendable {
        public var items: [Item]

        public init(_ items: [Item]) {
            self.items = items
        }
    }
}
