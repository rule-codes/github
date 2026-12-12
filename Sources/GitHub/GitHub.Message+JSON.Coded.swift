public import JSON

extension GitHub.Message {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("message", JSON.String()),
            JSON.Member("documentation_url", JSON.Optional(JSON.String(), nulls: .omitted), absent: .some(nil)),
            JSON.Member("type", JSON.Optional(JSON.String(), nulls: .omitted), absent: .some(nil))
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Message {
            let output = try object.parse(&input)
            return GitHub.Message(message: output.0, documentation: output.1, type: output.2)
        }

        public func serialize(_ output: borrowing GitHub.Message, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                (output.message, output.documentation, output.type),
                into: &buffer
            )
        }
    }
}

extension GitHub.Message: JSON.Coded {
    public static var coder: Coder { Coder() }
}
