public import JSON

extension GitHub.Traffic.Clones: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("count", .number(value.count)),
            ("uniques", .number(value.uniques)),
            ("clones", .array(value.clones.map { GitHub.Traffic.Sample.serialize($0) })),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        var samples: [GitHub.Traffic.Sample] = []
        for sample in try GitHub.Reading.array(json["clones"]) {
            samples.append(try GitHub.Traffic.Sample.deserialize(sample))
        }
        return Self(count: try GitHub.Reading.count(json["count"]), uniques: try GitHub.Reading.count(json["uniques"]), clones: samples)
    }
}

extension GitHub.Traffic.Clones: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
