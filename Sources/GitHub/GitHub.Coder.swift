import Coder
public import JSON

extension GitHub {
    @frozen public struct Coder<Value: JSON.Serializable>: Sendable {
        public init() {}
    }
}

extension GitHub.Coder: JSON.Coding {
    public typealias Input = JSON.Span.Stream

    public typealias Output = Value

    public typealias Buffer = [UInt8]

    public typealias Failure = JSON.Error

    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Value {
        try Value.deserialize(try JSON.deserialize(events: &input))
    }

    public func serialize(_ output: Value, into buffer: inout [UInt8]) throws(JSON.Error) {
        buffer += Value.serialize(output).serialize(as: [UInt8].self)
    }
}
