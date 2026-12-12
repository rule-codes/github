import JSON

extension GitHub.Reading {
    struct Count: Sendable {}
}

extension GitHub.Reading.Count: JSON.Coding {
    typealias Input = JSON.Span.Stream

    typealias Output = UInt64

    typealias Buffer = [UInt8]

    typealias Failure = JSON.Error

    var shape: JSON.Shape { .integer }

    func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> UInt64 {
        let number = try JSON.Number<Int64>().parse(&input)
        guard let count = UInt64(exactly: number) else { throw .typeMismatch(expected: "count", got: "\(number)") }
        return count
    }

    func serialize(_ output: borrowing UInt64, into buffer: inout [UInt8]) throws(JSON.Error) {
        buffer.append(contentsOf: output.description.utf8)
    }
}
