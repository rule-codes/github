public import JSON

extension GitHub.Issue.Summary {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("number", JSON.Number<Int>()),
            JSON.Member("node_id", JSON.String()),
            JSON.Member("title", JSON.String()),
            JSON.Member("state", JSON.String())
        )

        public init() {}
    }
}

extension GitHub.Issue.Summary.Coder {
    public var shape: JSON.Shape { object.shape }

    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Issue.Summary {
        let output = try object.parse(&input)
        guard let state = GitHub.Issue.State(rawValue: output.3) else { throw .typeMismatch(expected: "state", got: output.3) }
        return GitHub.Issue.Summary(number: .init(output.0), nodeID: output.1, title: output.2, state: state)
    }

    public func serialize(_ output: borrowing GitHub.Issue.Summary, into buffer: inout [UInt8]) throws(JSON.Error) {
        try object.serialize(
            (output.number.underlying, output.nodeID, output.title, output.state.rawValue),
            into: &buffer
        )
    }
}

extension GitHub.Issue.Summary: JSON.Coded {
    public static var coder: Coder { Coder() }
}
