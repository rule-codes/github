import IETF_RFC_3986
public import JSON

extension GitHub.OAuth.Exchange {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("client_id", JSON.String()),
            JSON.Member("client_secret", JSON.String()),
            JSON.Member("code", JSON.String()),
            JSON.Member("redirect_uri", JSON.Optional(JSON.String(), nulls: .omitted), absent: .some(nil)),
            JSON.Member("code_verifier", JSON.Optional(JSON.String(), nulls: .omitted), absent: .some(nil))
        )

        public init() {}
    }
}

extension GitHub.OAuth.Exchange.Coder {
    public var shape: JSON.Shape { object.shape }

    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.OAuth.Exchange {
        let output = try object.parse(&input)
        return GitHub.OAuth.Exchange(
            client: output.0,
            secret: output.1,
            code: output.2,
            redirect: try GitHub.Reading.uri(output.3),
            verifier: output.4
        )
    }

    public func serialize(_ output: borrowing GitHub.OAuth.Exchange, into buffer: inout [UInt8]) throws(JSON.Error) {
        try object.serialize(
            (output.client, output.secret, output.code, output.redirect.map(GitHub.Reading.text), output.verifier),
            into: &buffer
        )
    }
}

extension GitHub.OAuth.Exchange: JSON.Coded {
    public static var coder: Coder { Coder() }
}
