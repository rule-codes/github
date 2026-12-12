public import JSON

extension GitHub.Issue.Note {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("body", JSON.String())
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Issue.Note {
            let output = try object.parse(&input)
            return GitHub.Issue.Note(body: output)
        }

        public func serialize(_ output: borrowing GitHub.Issue.Note, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                output.body,
                into: &buffer
            )
        }
    }
}

extension GitHub.Issue.Note: JSON.Coded {
    public static var coder: Coder { Coder() }
}
