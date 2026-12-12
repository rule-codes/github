import Email
public import JSON

extension GitHub.User.Email: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("email", .string("\(value.email)")),
            ("primary", .bool(value.primary)),
            ("verified", .bool(value.verified)),
            ("visibility", GitHub.Reading.string(value.visibility)),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(
            email: try GitHub.Reading.address(json["email"]),
            primary: try GitHub.Reading.flag(json["primary"]),
            verified: try GitHub.Reading.flag(json["verified"]),
            visibility: try GitHub.Reading.optional(json["visibility"])
        )
    }
}

extension GitHub.User.Email: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}

extension GitHub.User.Email: GitHub.Listed {}
