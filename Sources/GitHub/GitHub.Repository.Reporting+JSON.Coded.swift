public import JSON

extension GitHub.Repository.Reporting {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("enabled", JSON.Bool())
        )

        public init() {}
    }
}

extension GitHub.Repository.Reporting.Coder {
    public var shape: JSON.Shape { object.shape }

    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Repository.Reporting {
        let output = try object.parse(&input)
        return GitHub.Repository.Reporting(isEnabled: output)
    }

    public func serialize(_ output: borrowing GitHub.Repository.Reporting, into buffer: inout [UInt8]) throws(JSON.Error) {
        try object.serialize(
            output.isEnabled,
            into: &buffer
        )
    }
}

extension GitHub.Repository.Reporting: JSON.Coded {
    public static var coder: Coder { Coder() }
}
