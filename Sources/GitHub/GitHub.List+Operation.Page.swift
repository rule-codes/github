public import Operation
public import Operation_Walk

extension GitHub.List: Operation.Page {
    public var elements: [Item] { items }

    public func next(after request: Request) -> Request? {
        next.map { request.page($0.number, size: $0.size) }
    }
}
