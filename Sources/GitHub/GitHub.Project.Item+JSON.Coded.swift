public import JSON

extension GitHub.Project.Item: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([("data", .object([("addProjectV2ItemById", .object([("item", .object([("id", .string(value.id))]))]))]))])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        let id = try GitHub.Reading.text(json["data"]["addProjectV2ItemById"]["item"]["id"])
        guard !id.isEmpty else { throw .typeMismatch(expected: "item id", got: id) }
        return Self(id: id)
    }
}

extension GitHub.Project.Item: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
