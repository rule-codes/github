public import JSON

extension GitHub.Repository.Security {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("secret_scanning", JSON.Object(JSON.Member("status", JSON.String())))
        )

        public init() {}
    }
}

extension GitHub.Repository.Security.Coder {
    public var shape: JSON.Shape { object.shape }

    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Repository.Security {
        let output = try object.parse(&input)
        return GitHub.Repository.Security(isScanning: output == "enabled")
    }

    public func serialize(_ output: borrowing GitHub.Repository.Security, into buffer: inout [UInt8]) throws(JSON.Error) {
        try object.serialize(
            output.isScanning ? "enabled" : "disabled",
            into: &buffer
        )
    }
}

extension GitHub.Repository.Security: JSON.Coded {
    public static var coder: Coder { Coder() }
}
