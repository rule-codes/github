public import JSON

extension GitHub.Issue {
    @frozen public struct Draft: Hashable, Sendable {
        public let title: String
        public let body: String
        public let labels: [String]

        public init(title: String, body: String, labels: [String] = []) {
            self.title = title
            self.body = body
            self.labels = labels
        }
    }
}

extension GitHub.Issue.Draft: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        var members: [(String, JSON)] = [("title", .string(value.title)), ("body", .string(value.body))]
        if !value.labels.isEmpty { members.append(("labels", .array(value.labels.map { JSON.string($0) }))) }
        return .object(members)
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        var labels: [String] = []
        if !json["labels"].isNull {
            for label in try GitHub.Reading.array(json["labels"]) { labels.append(try GitHub.Reading.text(label)) }
        }
        return Self(title: try GitHub.Reading.text(json["title"]), body: try GitHub.Reading.text(json["body"]), labels: labels)
    }
}

extension GitHub.Issue.Draft: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
