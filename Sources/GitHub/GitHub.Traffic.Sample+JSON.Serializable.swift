import IETF_RFC_3339
public import JSON

extension GitHub.Traffic.Sample: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([("timestamp", .string("\(value.timestamp)")), ("count", .number(value.count)), ("uniques", .number(value.uniques))])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(
            timestamp: try GitHub.Reading.time(json["timestamp"]),
            count: try GitHub.Reading.count(json["count"]),
            uniques: try GitHub.Reading.count(json["uniques"])
        )
    }
}
