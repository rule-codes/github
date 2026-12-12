public import JSON
import Tagged

extension GitHub.Branch.Summary {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("name", JSON.String()),
            JSON.Member("commit", JSON.Object(JSON.Member("sha", JSON.String()))),
            JSON.Member("protected", JSON.Bool(), absent: false)
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Branch.Summary {
            let output = try object.parse(&input)
            return GitHub.Branch.Summary(name: .init(output.0), commit: output.1, protected: output.2)
        }

        public func serialize(_ output: borrowing GitHub.Branch.Summary, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                (output.name.underlying, output.commit, output.protected),
                into: &buffer
            )
        }
    }
}

extension GitHub.Branch.Summary: JSON.Coded {
    public static var coder: Coder { Coder() }
}

extension GitHub.Branch.Summary: GitHub.Listed {}
