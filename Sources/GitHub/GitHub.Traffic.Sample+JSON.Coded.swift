import IETF_RFC_3339
public import JSON

extension GitHub.Traffic.Sample {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("timestamp", JSON.String()),
            JSON.Member("count", GitHub.Reading.Count()),
            JSON.Member("uniques", GitHub.Reading.Count())
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Traffic.Sample {
            let output = try object.parse(&input)
            return GitHub.Traffic.Sample(timestamp: try GitHub.Reading.time(output.0), count: output.1, uniques: output.2)
        }

        public func serialize(_ output: borrowing GitHub.Traffic.Sample, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                (GitHub.Reading.text(output.timestamp), output.count, output.uniques),
                into: &buffer
            )
        }
    }
}

extension GitHub.Traffic.Sample: JSON.Coded {
    public static var coder: Coder { Coder() }
}
