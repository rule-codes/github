public import JSON

extension GitHub.Project.Item {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("data", JSON.Object(JSON.Member("addProjectV2ItemById", JSON.Object(JSON.Member("item", JSON.Object(JSON.Member("id", JSON.String())))))))
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Project.Item {
            let output = try object.parse(&input)
            guard !output.isEmpty else { throw .typeMismatch(expected: "item id", got: output) }
            return GitHub.Project.Item(id: output)
        }

        public func serialize(_ output: borrowing GitHub.Project.Item, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                output.id,
                into: &buffer
            )
        }
    }
}

extension GitHub.Project.Item: JSON.Coded {
    public static var coder: Coder { Coder() }
}
