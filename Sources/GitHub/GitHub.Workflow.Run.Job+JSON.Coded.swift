import IETF_RFC_3339
public import JSON

extension GitHub.Workflow.Run.Job: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("id", value.id.map { JSON.number($0) } ?? .null),
            ("name", .string(value.name)),
            ("created_at", value.queued.map { JSON.string("\($0)") } ?? .null),
            ("started_at", value.started.map { JSON.string("\($0)") } ?? .null),
            ("completed_at", value.completed.map { JSON.string("\($0)") } ?? .null),
            ("conclusion", GitHub.Reading.string(value.conclusion?.rawValue)),
            ("runner_name", GitHub.Reading.string(value.runner)),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(
            id: Int64(json["id"]).flatMap { UInt64(exactly: $0) },
            name: try GitHub.Reading.text(json["name"]),
            queued: try GitHub.Reading.moment(json["created_at"]),
            started: try GitHub.Reading.moment(json["started_at"]),
            completed: try GitHub.Reading.moment(json["completed_at"]),
            conclusion: json["conclusion"].isString ? .init(rawValue: String(json["conclusion"])) : nil,
            runner: json["runner_name"].isString ? String(json["runner_name"]) : nil
        )
    }
}

extension GitHub.Workflow.Run.Job: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}

extension GitHub.Workflow.Run.Job: GitHub.Listed {
    public static var member: String? { "jobs" }
}
