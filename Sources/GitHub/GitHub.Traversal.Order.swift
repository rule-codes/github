extension GitHub.Traversal {
    @frozen public struct Order<Element>: Sendable {
        private let body: @Sendable ([Element]) -> [Element]

        public init(_ body: @escaping @Sendable ([Element]) -> [Element]) {
            self.body = body
        }
    }
}

extension GitHub.Traversal.Order {
    public static var server: Self { Self { $0 } }

    public func callAsFunction(_ elements: [Element]) -> [Element] {
        self.body(elements)
    }
}
