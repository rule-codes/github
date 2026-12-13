import Cardinal
public import JSON

extension GitHub.Branch.Comparison {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("ahead_by", JSON.Number<Int>()),
            JSON.Member("behind_by", JSON.Number<Int>())
        )

        public init() {}
    }
}

extension GitHub.Branch.Comparison.Coder {
    public var shape: JSON.Shape { object.shape }

    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Branch.Comparison {
        let output = try object.parse(&input)
        return GitHub.Branch.Comparison(ahead: try GitHub.Reading.count(output.0), behind: try GitHub.Reading.count(output.1))
    }

    public func serialize(_ output: borrowing GitHub.Branch.Comparison, into buffer: inout [UInt8]) throws(JSON.Error) {
        try object.serialize(
            (Int(clamping: output.ahead), Int(clamping: output.behind)),
            into: &buffer
        )
    }
}

extension GitHub.Branch.Comparison: JSON.Coded {
    public static var coder: Coder { Coder() }
}
