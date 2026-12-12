public import JSON
import Tagged

extension GitHub.Repository.Summary: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("id", .number(value.id.underlying)),
            ("name", .string(value.name.underlying)),
            ("archived", .bool(value.archived)),
            ("disabled", .bool(value.disabled)),
            ("fork", .bool(value.fork)),
            ("visibility", .string(value.visibility.rawValue)),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        let visibility = try GitHub.Reading.text(json["visibility"])
        guard let kind = GitHub.Repository.Visibility(rawValue: visibility) else {
            throw .typeMismatch(expected: "visibility", got: visibility)
        }
        return Self(
            id: .init(try GitHub.Reading.count(json["id"])),
            name: .init(try GitHub.Reading.text(json["name"])),
            archived: try GitHub.Reading.flag(json["archived"]),
            disabled: try GitHub.Reading.flag(json["disabled"]),
            fork: try GitHub.Reading.flag(json["fork"]),
            visibility: kind
        )
    }
}

extension GitHub.Repository.Summary: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}

extension GitHub.Repository.Summary: GitHub.Listed {}

extension GitHub.Repository.Summary: Identifiable {}
