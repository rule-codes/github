public import JSON

extension GitHub.Message: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        var members: [(String, JSON)] = [("message", .string(value.message))]
        if let documentation = value.documentation { members.append(("documentation_url", .string(documentation))) }
        if let type = value.type { members.append(("type", .string(type))) }
        return .object(members)
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(
            message: try GitHub.Reading.text(json["message"]),
            documentation: try GitHub.Reading.optional(json["documentation_url"]),
            type: try GitHub.Reading.optional(json["type"])
        )
    }
}

extension GitHub.Message: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
