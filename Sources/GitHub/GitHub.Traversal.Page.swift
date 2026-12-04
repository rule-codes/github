extension GitHub.Traversal {
    /// One page of a listing: its elements, and the request for the page after it, if there is one.
    public struct Page<Request, Element> {
        public let elements: [Element]
        public let next: Request?

        public init(elements: [Element], next: Request?) {
            self.elements = elements
            self.next = next
        }
    }
}

extension GitHub.Traversal.Page: Equatable where Request: Equatable, Element: Equatable {}

extension GitHub.Traversal.Page: Sendable where Request: Sendable, Element: Sendable {}
