public import JSON

extension GitHub.Commit: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("sha", .string(value.sha)),
            ("parents", .array(value.parents.map { JSON.object([("sha", .string($0))]) })),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        var parents: [String] = []
        for parent in try GitHub.Reading.array(json["parents"]) {
            parents.append(try GitHub.Reading.text(parent["sha"]))
        }
        return Self(sha: try GitHub.Reading.text(json["sha"]), parents: parents)
    }
}

extension GitHub.Commit: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
