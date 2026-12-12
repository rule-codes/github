import JSON

extension GitHub.Reading {
    struct Present: Sendable {}
}

extension GitHub.Reading.Present: JSON.Coding {
    typealias Input = JSON.Span.Stream

    typealias Output = Bool

    typealias Buffer = [UInt8]

    typealias Failure = JSON.Error

    func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Bool {
        switch input.peek() {
        case UInt8(ascii: "n"):
            try input.expect(.null)
            return false

        case UInt8(ascii: "["):
            try input.expect(.arrayStart)
            guard input.peek() != UInt8(ascii: "]") else {
                try input.expect(.arrayEnd)
                return false
            }
            while true {
                try input.skip()
                switch try input.next() {
                case .comma: continue
                case .arrayEnd: return true
                default: throw .invalidSyntax(message: "expected ',' or ']' in an array", location: input.position().location)
                }
            }

        default:
            try input.skip()
            return false
        }
    }

    func serialize(_ output: borrowing Bool, into buffer: inout [UInt8]) throws(JSON.Error) {
        let present = copy output
        buffer.append(contentsOf: (present ? "[{}]" : "null").utf8)
    }
}
