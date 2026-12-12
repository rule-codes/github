import IETF_RFC_3986
public import JSON

extension GitHub.Repository.License: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("key", .string(value.key)),
            ("name", .string(value.name)),
            ("spdx_id", .string(value.spdx)),
            ("url", value.url.map { JSON.string("\($0)") } ?? .null),
            ("node_id", .string(value.node)),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(
            key: try GitHub.Reading.text(json["key"]),
            name: try GitHub.Reading.text(json["name"]),
            spdx: try GitHub.Reading.text(json["spdx_id"]),
            url: json["url"].isNull ? nil : try GitHub.Reading.uri(json["url"]),
            node: try GitHub.Reading.text(json["node_id"])
        )
    }
}
