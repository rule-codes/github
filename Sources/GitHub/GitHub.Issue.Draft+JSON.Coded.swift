public import JSON

extension GitHub.Issue.Draft {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("title", JSON.String()),
            JSON.Member("body", JSON.String()),
            JSON.Member("labels", JSON.Optional(JSON.Array(JSON.String()), nulls: .omitted), absent: .some(nil))
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Issue.Draft {
            let output = try object.parse(&input)
            return GitHub.Issue.Draft(title: output.0, body: output.1, labels: output.2 ?? [])
        }

        public func serialize(_ output: borrowing GitHub.Issue.Draft, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                (output.title, output.body, output.labels.isEmpty ? nil : output.labels),
                into: &buffer
            )
        }
    }
}

extension GitHub.Issue.Draft: JSON.Coded {
    public static var coder: Coder { Coder() }
}
