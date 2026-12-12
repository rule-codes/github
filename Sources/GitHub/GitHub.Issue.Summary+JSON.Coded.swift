public import JSON

extension GitHub.Issue.Summary: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("number", .number(value.number)),
            ("node_id", .string(value.nodeID)),
            ("title", .string(value.title)),
            ("state", .string(value.state.rawValue)),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        let state = try GitHub.Reading.text(json["state"])
        guard let kind = GitHub.Issue.State(rawValue: state) else { throw .typeMismatch(expected: "state", got: state) }
        return Self(
            number: try GitHub.Reading.integer(json["number"]),
            nodeID: try GitHub.Reading.text(json["node_id"]),
            title: try GitHub.Reading.text(json["title"]),
            state: kind
        )
    }
}

extension GitHub.Issue.Summary: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
