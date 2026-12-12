public import JSON

extension GitHub.OAuth.Token {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("access_token", JSON.String()),
            JSON.Member("token_type", JSON.String()),
            JSON.Member("scope", GitHub.Reading.Text(), absent: .some(nil))
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.OAuth.Token {
            let output = try object.parse(&input)
            guard !output.0.isEmpty else { throw .typeMismatch(expected: "access token", got: output.0) }
            return GitHub.OAuth.Token(value: output.0, type: output.1, scope: output.2 ?? "")
        }

        public func serialize(_ output: borrowing GitHub.OAuth.Token, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                (output.value, output.type, output.scope),
                into: &buffer
            )
        }
    }
}

extension GitHub.OAuth.Token: JSON.Coded {
    public static var coder: Coder { Coder() }
}
