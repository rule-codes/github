public import JSON

extension GitHub.Ruleset: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("id", .number(value.id)),
            ("name", .string(value.name)),
            ("target", .string(value.target)),
            ("enforcement", .string(value.enforcement)),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(
            id: try GitHub.Reading.count(json["id"]),
            name: try GitHub.Reading.text(json["name"]),
            target: try GitHub.Reading.text(json["target"]),
            enforcement: try GitHub.Reading.text(json["enforcement"])
        )
    }
}

extension GitHub.Ruleset: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}

extension GitHub.Ruleset: GitHub.Listed {}
