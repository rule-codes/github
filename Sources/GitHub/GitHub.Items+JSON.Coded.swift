public import JSON

extension GitHub.Items {
    public struct Coder: JSON.Coding {
        let array = JSON.Array(Item.coder)

        public init() {}
    }
}

extension GitHub.Items.Coder {
    public var shape: JSON.Shape { array.shape }

    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Items<Item> {
        GitHub.Items(try array.parse(&input))
    }

    public func serialize(_ output: borrowing GitHub.Items<Item>, into buffer: inout [UInt8]) throws(JSON.Error) {
        try array.serialize(output.items, into: &buffer)
    }
}

extension GitHub.Items.Coder: Sendable where Item.Codec: Sendable {}

extension GitHub.Items: JSON.Coded {
    public static var coder: Coder { Coder() }
}
