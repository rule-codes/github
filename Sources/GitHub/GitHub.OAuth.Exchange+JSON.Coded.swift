import IETF_RFC_3986
public import JSON

extension GitHub.OAuth.Exchange: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        var members: [(String, JSON)] = [
            ("client_id", .string(value.client)),
            ("client_secret", .string(value.secret)),
            ("code", .string(value.code)),
        ]
        if let redirect = value.redirect { members.append(("redirect_uri", .string("\(redirect)"))) }
        return .object(members)
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(
            client: try GitHub.Reading.text(json["client_id"]),
            secret: try GitHub.Reading.text(json["client_secret"]),
            code: try GitHub.Reading.text(json["code"]),
            redirect: json["redirect_uri"].isNull ? nil : try GitHub.Reading.uri(json["redirect_uri"])
        )
    }
}

extension GitHub.OAuth.Exchange: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
