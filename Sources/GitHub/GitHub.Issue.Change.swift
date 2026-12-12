public import JSON

extension GitHub.Issue {
    @frozen public struct Change: Hashable, Sendable {
        public let state: GitHub.Issue.State

        public init(state: GitHub.Issue.State) {
            self.state = state
        }
    }
}

extension GitHub.Issue.Change: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([("state", .string(value.state.rawValue))])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        let state = try GitHub.Reading.text(json["state"])
        guard let kind = GitHub.Issue.State(rawValue: state) else { throw .typeMismatch(expected: "state", got: state) }
        return Self(state: kind)
    }
}

extension GitHub.Issue.Change: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
