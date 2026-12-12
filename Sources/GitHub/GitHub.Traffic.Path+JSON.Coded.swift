import IETF_RFC_3986
public import JSON

extension GitHub.Traffic.Path {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("path", JSON.String()),
            JSON.Member("title", JSON.String()),
            JSON.Member("count", GitHub.Reading.Count()),
            JSON.Member("uniques", GitHub.Reading.Count())
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Traffic.Path {
            let output = try object.parse(&input)
            let path: IETF.RFC.`3986`.URI.Path
            do throws(IETF.RFC.`3986`.URI.Path.Error) {
                path = try IETF.RFC.`3986`.URI.Path(output.0)
            } catch {
                throw .typeMismatch(expected: "path", got: output.0)
            }
            return GitHub.Traffic.Path(path: path, title: output.1, count: output.2, uniques: output.3)
        }

        public func serialize(_ output: borrowing GitHub.Traffic.Path, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                (GitHub.Reading.text(output.path), output.title, output.count, output.uniques),
                into: &buffer
            )
        }
    }
}

extension GitHub.Traffic.Path: JSON.Coded {
    public static var coder: Coder { Coder() }
}

extension GitHub.Traffic.Path: GitHub.Listed {}
