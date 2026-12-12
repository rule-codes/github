import IETF_RFC_3986
public import JSON
import Tagged

extension GitHub.Owner.Summary: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("login", .string(value.login.underlying)),
            ("id", .number(value.id.underlying)),
            ("node_id", .string(value.node)),
            ("avatar_url", .string("\(value.avatar)")),
            ("gravatar_id", .string(value.gravatar)),
            ("url", .string("\(value.url)")),
            ("html_url", .string("\(value.html)")),
            ("type", .string(value.type)),
            ("site_admin", .bool(value.isSiteAdmin)),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(
            id: .init(try GitHub.Reading.count(json["id"])),
            login: .init(try GitHub.Reading.text(json["login"])),
            node: try GitHub.Reading.text(json["node_id"]),
            avatar: try GitHub.Reading.uri(json["avatar_url"]),
            gravatar: try GitHub.Reading.text(json["gravatar_id"]),
            url: try GitHub.Reading.uri(json["url"]),
            html: try GitHub.Reading.uri(json["html_url"]),
            type: try GitHub.Reading.text(json["type"]),
            isSiteAdmin: try GitHub.Reading.flag(json["site_admin"])
        )
    }
}
