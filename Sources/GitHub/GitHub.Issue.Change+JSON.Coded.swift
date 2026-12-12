public import JSON

extension GitHub.Issue.Change {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("state", JSON.String())
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Issue.Change {
            let output = try object.parse(&input)
            guard let state = GitHub.Issue.State(rawValue: output) else { throw .typeMismatch(expected: "state", got: output) }
            return GitHub.Issue.Change(state: state)
        }

        public func serialize(_ output: borrowing GitHub.Issue.Change, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                output.state.rawValue,
                into: &buffer
            )
        }
    }
}

extension GitHub.Issue.Change: JSON.Coded {
    public static var coder: Coder { Coder() }
}
