public import JSON
import Tagged

extension GitHub.Branch.Head {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("name", JSON.String()),
            JSON.Member("commit", JSON.Object(JSON.Member("sha", JSON.String()), JSON.Member("commit", JSON.Object(JSON.Member("tree", JSON.Object(JSON.Member("sha", JSON.String())))))))
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Branch.Head {
            let output = try object.parse(&input)
            return GitHub.Branch.Head(name: .init(output.0), commit: output.1.0, tree: output.1.1)
        }

        public func serialize(_ output: borrowing GitHub.Branch.Head, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                (output.name.underlying, (output.commit, output.tree)),
                into: &buffer
            )
        }
    }
}

extension GitHub.Branch.Head: JSON.Coded {
    public static var coder: Coder { Coder() }
}
