import IETF_RFC_3339
public import JSON
import Tagged

extension GitHub.Issue.Comments.Entry: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("id", .number(value.id.underlying)),
            ("body", .string(value.body)),
            ("user", .object([("login", .string(value.author.underlying))])),
            ("author_association", .string(value.association)),
            ("performed_via_github_app", value.app.map { JSON.object([("slug", .string($0))]) } ?? .null),
            ("created_at", .string("\(value.created)")),
            ("html_url", .string(value.address)),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        guard let id = Int64(json["id"]) else { throw .typeMismatch(expected: "id", got: GitHub.Reading.kind(json["id"])) }
        let app = json["performed_via_github_app"]["slug"]
        return Self(
            id: .init(id),
            body: try GitHub.Reading.text(json["body"]),
            author: .init(try GitHub.Reading.text(json["user"]["login"])),
            association: String(json["author_association"]),
            app: app.isString ? String(app) : nil,
            created: try GitHub.Reading.time(json["created_at"]),
            address: String(json["html_url"])
        )
    }
}

extension GitHub.Issue.Comments.Entry: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}

extension GitHub.Issue.Comments.Entry: GitHub.Listed {}
