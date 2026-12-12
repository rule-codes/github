public import JSON

extension GitHub.Repository.Entry: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        value == .directory ? .array([]) : .object([("type", .string(value.rawValue))])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        if json.isArray { return .directory }
        let type = try GitHub.Reading.text(json["type"])
        guard let entry = Self(rawValue: type) else { throw .typeMismatch(expected: "entry", got: type) }
        return entry
    }
}

extension GitHub.Repository.Entry: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
