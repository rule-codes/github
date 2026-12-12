public import JSON

extension GitHub.Ruleset.Rule {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("type", JSON.String()),
            JSON.Member("ruleset_id", GitHub.Reading.Count())
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Ruleset.Rule {
            let output = try object.parse(&input)
            return GitHub.Ruleset.Rule(type: output.0, ruleset: output.1)
        }

        public func serialize(_ output: borrowing GitHub.Ruleset.Rule, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                (output.type, output.ruleset),
                into: &buffer
            )
        }
    }
}

extension GitHub.Ruleset.Rule: JSON.Coded {
    public static var coder: Coder { Coder() }
}

extension GitHub.Ruleset.Rule: GitHub.Listed {}
