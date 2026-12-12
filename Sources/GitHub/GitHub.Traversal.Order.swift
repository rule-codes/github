extension GitHub.Traversal {
    @frozen public struct Order<Element>: Sendable {
        private let body: (@Sendable ([Element]) -> [Element])?

        public init(_ body: @escaping @Sendable ([Element]) -> [Element]) {
            self.body = body
        }

        private init() {
            self.body = nil
        }
    }
}

extension GitHub.Traversal.Order {
    public static var server: Self { Self() }

    public func callAsFunction(_ elements: [Element]) -> [Element] {
        self.body?(elements) ?? elements
    }
}
