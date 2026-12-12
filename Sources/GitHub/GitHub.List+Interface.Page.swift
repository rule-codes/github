public import Interface
public import Interface_Walk

extension GitHub.List: Interface.Page {
    public var elements: [Item] { items }

    public func next(after request: Request) -> Request? {
        next.map { request.page($0.number, size: $0.size) }
    }
}
