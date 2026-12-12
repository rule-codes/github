public import JSON

extension GitHub.Commit {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("sha", JSON.String()),
            JSON.Member("parents", JSON.Array(JSON.Object(JSON.Member("sha", JSON.String()))))
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Commit {
            let output = try object.parse(&input)
            return GitHub.Commit(sha: output.0, parents: output.1)
        }

        public func serialize(_ output: borrowing GitHub.Commit, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                (output.sha, output.parents),
                into: &buffer
            )
        }
    }
}

extension GitHub.Commit: JSON.Coded {
    public static var coder: Coder { Coder() }
}
