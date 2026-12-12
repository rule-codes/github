public import JSON

extension GitHub.Repository.Reporting: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([("enabled", .bool(value.isEnabled))])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(isEnabled: try GitHub.Reading.flag(json["enabled"]))
    }
}

extension GitHub.Repository.Reporting: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
