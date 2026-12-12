public import JSON

extension GitHub.Traffic.Referrer: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([("referrer", .string(value.referrer)), ("count", .number(value.count)), ("uniques", .number(value.uniques))])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(
            referrer: try GitHub.Reading.text(json["referrer"]),
            count: try GitHub.Reading.count(json["count"]),
            uniques: try GitHub.Reading.count(json["uniques"])
        )
    }
}

extension GitHub.Traffic.Referrer: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}

extension GitHub.Traffic.Referrer: GitHub.Listed {}
