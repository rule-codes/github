public import JSON

extension GitHub.OAuth.Token: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([("access_token", .string(value.value)), ("token_type", .string(value.type)), ("scope", .string(value.scope))])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        let value = try GitHub.Reading.text(json["access_token"])
        guard !value.isEmpty else { throw .typeMismatch(expected: "access token", got: value) }
        return Self(value: value, type: try GitHub.Reading.text(json["token_type"]), scope: String(json["scope"]))
    }
}

extension GitHub.OAuth.Token: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
