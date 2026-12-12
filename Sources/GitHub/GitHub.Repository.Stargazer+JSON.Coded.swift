import IETF_RFC_3339
public import JSON

extension GitHub.Repository.Stargazer: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([("starred_at", .string("\(value.starred)")), ("user", GitHub.User.Summary.serialize(value.user))])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(user: try GitHub.User.Summary.deserialize(json["user"]), starred: try GitHub.Reading.time(json["starred_at"]))
    }
}

extension GitHub.Repository.Stargazer: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}

extension GitHub.Repository.Stargazer: GitHub.Listed {}
