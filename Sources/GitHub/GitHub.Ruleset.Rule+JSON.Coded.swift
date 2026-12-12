public import JSON

extension GitHub.Ruleset.Rule: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("type", .string(value.type)),
            ("ruleset_id", .number(value.ruleset)),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(
            type: try GitHub.Reading.text(json["type"]),
            ruleset: try GitHub.Reading.count(json["ruleset_id"])
        )
    }
}

extension GitHub.Ruleset.Rule: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}

extension GitHub.Ruleset.Rule: GitHub.Listed {}
