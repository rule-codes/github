import IETF_RFC_3339
public import JSON
import Tagged

extension GitHub.Issue.Comments.Entry {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("id", JSON.Number<Int64>()),
            JSON.Member("body", JSON.String()),
            JSON.Member("user", JSON.Object(JSON.Member("login", JSON.String()))),
            JSON.Member("author_association", GitHub.Reading.Text(), absent: .some(nil)),
            JSON.Member("performed_via_github_app", JSON.Optional(JSON.Object(JSON.Member("slug", GitHub.Reading.Text(), absent: .some(nil)))), absent: .some(nil)),
            JSON.Member("created_at", JSON.String()),
            JSON.Member("html_url", GitHub.Reading.Text(), absent: .some(nil))
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Issue.Comments.Entry {
            let output = try object.parse(&input)
            return GitHub.Issue.Comments.Entry(
                id: .init(output.0),
                body: output.1,
                author: .init(output.2),
                association: output.3 ?? "",
                app: output.4.flatMap { $0 },
                created: try GitHub.Reading.time(output.5),
                address: output.6 ?? ""
            )
        }

        public func serialize(_ output: borrowing GitHub.Issue.Comments.Entry, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                (
                    output.id.underlying,
                    output.body,
                    output.author.underlying,
                    output.association,
                    output.app.map { .some($0) },
                    GitHub.Reading.text(output.created),
                    output.address
                ),
                into: &buffer
            )
        }
    }
}

extension GitHub.Issue.Comments.Entry: JSON.Coded {
    public static var coder: Coder { Coder() }
}

extension GitHub.Issue.Comments.Entry: GitHub.Listed {}
