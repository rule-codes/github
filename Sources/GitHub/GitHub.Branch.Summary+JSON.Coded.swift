public import JSON
import Tagged

extension GitHub.Branch.Summary: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("name", .string(value.name.underlying)),
            ("commit", .object([("sha", .string(value.commit))])),
            ("protected", .bool(value.protected)),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(
            name: .init(try GitHub.Reading.text(json["name"])),
            commit: try GitHub.Reading.text(json["commit"]["sha"]),
            protected: Bool(json["protected"]) ?? false
        )
    }
}

extension GitHub.Branch.Summary: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}

extension GitHub.Branch.Summary: GitHub.Listed {}
