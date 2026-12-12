public import JSON

extension GitHub.Traffic.Views: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("count", .number(value.count)),
            ("uniques", .number(value.uniques)),
            ("views", .array(value.views.map { GitHub.Traffic.Sample.serialize($0) })),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        var samples: [GitHub.Traffic.Sample] = []
        for sample in try GitHub.Reading.array(json["views"]) {
            samples.append(try GitHub.Traffic.Sample.deserialize(sample))
        }
        return Self(count: try GitHub.Reading.count(json["count"]), uniques: try GitHub.Reading.count(json["uniques"]), views: samples)
    }
}

extension GitHub.Traffic.Views: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
