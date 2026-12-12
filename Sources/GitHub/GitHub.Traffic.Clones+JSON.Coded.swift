public import JSON

extension GitHub.Traffic.Clones {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("count", GitHub.Reading.Count()),
            JSON.Member("uniques", GitHub.Reading.Count()),
            JSON.Member("clones", JSON.Array(GitHub.Traffic.Sample.coder))
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Traffic.Clones {
            let output = try object.parse(&input)
            return GitHub.Traffic.Clones(count: output.0, uniques: output.1, clones: output.2)
        }

        public func serialize(_ output: borrowing GitHub.Traffic.Clones, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                (output.count, output.uniques, output.clones),
                into: &buffer
            )
        }
    }
}

extension GitHub.Traffic.Clones: JSON.Coded {
    public static var coder: Coder { Coder() }
}
