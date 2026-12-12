import IETF_RFC_3986
public import JSON
import Tagged

extension GitHub.Owner.Summary {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("login", JSON.String()),
            JSON.Member("id", GitHub.Reading.Count()),
            JSON.Member("node_id", JSON.String()),
            JSON.Member("avatar_url", JSON.String()),
            JSON.Member("gravatar_id", JSON.String()),
            JSON.Member("url", JSON.String()),
            JSON.Member("html_url", JSON.String()),
            JSON.Member("type", JSON.String()),
            JSON.Member("site_admin", JSON.Bool())
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Owner.Summary {
            let output = try object.parse(&input)
            return GitHub.Owner.Summary(
                id: .init(output.1),
                login: .init(output.0),
                node: output.2,
                avatar: try GitHub.Reading.uri(output.3),
                gravatar: output.4,
                url: try GitHub.Reading.uri(output.5),
                html: try GitHub.Reading.uri(output.6),
                type: output.7,
                isSiteAdmin: output.8
            )
        }

        public func serialize(_ output: borrowing GitHub.Owner.Summary, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                (
                    output.login.underlying,
                    output.id.underlying,
                    output.node,
                    GitHub.Reading.text(output.avatar),
                    output.gravatar,
                    GitHub.Reading.text(output.url),
                    GitHub.Reading.text(output.html),
                    output.type,
                    output.isSiteAdmin
                ),
                into: &buffer
            )
        }
    }
}

extension GitHub.Owner.Summary: JSON.Coded {
    public static var coder: Coder { Coder() }
}
