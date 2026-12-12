public import JSON

extension GitHub.Branch.Comparison: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([("ahead_by", .number(value.ahead)), ("behind_by", .number(value.behind))])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(ahead: try GitHub.Reading.integer(json["ahead_by"]), behind: try GitHub.Reading.integer(json["behind_by"]))
    }
}

extension GitHub.Branch.Comparison: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
