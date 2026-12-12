public import JSON

extension GitHub.Repository.Entry {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(JSON.Member("type", JSON.String()))

        public init() {}

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Repository.Entry {
            if input.peek() == UInt8(ascii: "[") {
                try input.skip()
                return .directory
            }
            let type = try object.parse(&input)
            guard let entry = GitHub.Repository.Entry(rawValue: type) else { throw .typeMismatch(expected: "entry", got: type) }
            return entry
        }

        public func serialize(_ output: borrowing GitHub.Repository.Entry, into buffer: inout [UInt8]) throws(JSON.Error) {
            guard output != .directory else {
                buffer.append(contentsOf: "[]".utf8)
                return
            }
            try object.serialize(output.rawValue, into: &buffer)
        }
    }
}

extension GitHub.Repository.Entry: JSON.Coded {
    public static var coder: Coder { Coder() }
}
