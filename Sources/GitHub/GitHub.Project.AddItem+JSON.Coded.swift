public import JSON

extension GitHub.Project.AddItem: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("query", .string(Self.mutation)),
            ("variables", .object([("projectId", .string(value.projectNodeID)), ("contentId", .string(value.contentNodeID))])),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(
            projectNodeID: try GitHub.Reading.text(json["variables"]["projectId"]),
            contentNodeID: try GitHub.Reading.text(json["variables"]["contentId"])
        )
    }
}

extension GitHub.Project.AddItem: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
