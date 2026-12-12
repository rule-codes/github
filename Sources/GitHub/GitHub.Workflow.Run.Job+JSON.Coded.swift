import IETF_RFC_3339
public import JSON

extension GitHub.Workflow.Run.Job {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("id", JSON.Optional(GitHub.Reading.Count()), absent: .some(nil)),
            JSON.Member("name", JSON.String()),
            JSON.Member("created_at", GitHub.Reading.Text(), absent: .some(nil)),
            JSON.Member("started_at", GitHub.Reading.Text(), absent: .some(nil)),
            JSON.Member("completed_at", GitHub.Reading.Text(), absent: .some(nil)),
            JSON.Member("conclusion", GitHub.Reading.Text(), absent: .some(nil)),
            JSON.Member("runner_name", GitHub.Reading.Text(), absent: .some(nil))
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Workflow.Run.Job {
            let output = try object.parse(&input)
            return GitHub.Workflow.Run.Job(
                id: output.0,
                name: output.1,
                queued: try GitHub.Reading.moment(output.2),
                started: try GitHub.Reading.moment(output.3),
                completed: try GitHub.Reading.moment(output.4),
                conclusion: output.5.flatMap(GitHub.Workflow.Run.Job.Conclusion.init(rawValue:)),
                runner: output.6
            )
        }

        public func serialize(_ output: borrowing GitHub.Workflow.Run.Job, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                (
                    output.id,
                    output.name,
                    output.queued.map(GitHub.Reading.text),
                    output.started.map(GitHub.Reading.text),
                    output.completed.map(GitHub.Reading.text),
                    output.conclusion?.rawValue,
                    output.runner
                ),
                into: &buffer
            )
        }
    }
}

extension GitHub.Workflow.Run.Job: JSON.Coded {
    public static var coder: Coder { Coder() }
}

extension GitHub.Workflow.Run.Job: GitHub.Listed {
    public static var member: String? { "jobs" }
}
