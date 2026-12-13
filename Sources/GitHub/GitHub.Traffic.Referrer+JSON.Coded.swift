public import JSON

extension GitHub.Traffic.Referrer {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("referrer", JSON.String()),
            JSON.Member("count", GitHub.Reading.Count()),
            JSON.Member("uniques", GitHub.Reading.Count())
        )

        public init() {}
    }
}

extension GitHub.Traffic.Referrer.Coder {
    public var shape: JSON.Shape { object.shape }

    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Traffic.Referrer {
        let output = try object.parse(&input)
        return GitHub.Traffic.Referrer(referrer: output.0, count: output.1, uniques: output.2)
    }

    public func serialize(_ output: borrowing GitHub.Traffic.Referrer, into buffer: inout [UInt8]) throws(JSON.Error) {
        try object.serialize(
            (output.referrer, output.count, output.uniques),
            into: &buffer
        )
    }
}

extension GitHub.Traffic.Referrer: JSON.Coded {
    public static var coder: Coder { Coder() }
}

extension GitHub.Traffic.Referrer: GitHub.Listed {}
