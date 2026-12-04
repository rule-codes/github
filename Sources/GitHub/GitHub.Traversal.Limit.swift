extension GitHub.Traversal {
    /// How far a listing is followed: at most `pages` pages and `items` elements.
    public struct Limit: Equatable, Hashable, Sendable {
        public let pages: UInt
        public let items: UInt

        /// The limit, or `nil` when either bound is zero.
        public init?(pages: UInt, items: UInt) {
            guard pages > 0, items > 0 else { return nil }
            self.pages = pages
            self.items = items
        }
    }
}
