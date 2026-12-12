import JSON

extension GitHub.Reading {
    struct Text: Sendable {}
}

extension GitHub.Reading.Text: JSON.Coding {
    typealias Input = JSON.Span.Stream

    typealias Output = String?

    typealias Buffer = [UInt8]

    typealias Failure = JSON.Error

    var shape: JSON.Shape { .optional(.string) }

    func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> String? {
        guard input.peek() == UInt8(ascii: "\"") else {
            try input.skip()
            return nil
        }
        return try JSON.String().parse(&input)
    }

    func serialize(_ output: borrowing String?, into buffer: inout [UInt8]) throws(JSON.Error) {
        try JSON.Optional(JSON.String()).serialize(output, into: &buffer)
    }
}
