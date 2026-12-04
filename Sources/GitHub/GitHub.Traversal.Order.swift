extension GitHub.Traversal {
    /// The order a finished listing is returned in.
    public struct Order<Element>: Sendable {
        private let body: @Sendable ([Element]) -> [Element]

        public init(_ body: @escaping @Sendable ([Element]) -> [Element]) {
            self.body = body
        }
    }
}

extension GitHub.Traversal.Order {
    /// The order GitHub sent.
    public static var server: Self { Self { $0 } }

    public func callAsFunction(_ elements: [Element]) -> [Element] {
        self.body(elements)
    }
}
