public import JSON
import Tagged

extension GitHub.Workflow.Run.Summary: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("id", GitHub.Reading.number(value.id.underlying)),
            ("status", GitHub.Reading.string(value.status?.rawValue)),
            ("conclusion", GitHub.Reading.string(value.conclusion)),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(
            id: .init(try GitHub.Reading.count(json["id"])),
            status: json["status"].isString ? .init(rawValue: String(json["status"])) : nil,
            conclusion: json["conclusion"].isString ? String(json["conclusion"]) : nil
        )
    }
}

extension GitHub.Workflow.Run.Summary: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}

extension GitHub.Workflow.Run.Summary: GitHub.Listed {
    public static var member: String? { "workflow_runs" }
}
