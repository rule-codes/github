public import JSON

extension GitHub.Issue {
    @frozen public struct Note: Hashable, Sendable {
        public let body: String

        public init(body: String) {
            self.body = body
        }
    }
}

extension GitHub.Issue.Note: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([("body", .string(value.body))])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(body: try GitHub.Reading.text(json["body"]))
    }
}

extension GitHub.Issue.Note: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
