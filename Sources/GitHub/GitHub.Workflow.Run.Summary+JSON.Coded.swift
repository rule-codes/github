public import JSON
import Tagged

extension GitHub.Workflow.Run.Summary {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("id", GitHub.Reading.Count()),
            JSON.Member("status", GitHub.Reading.Text(), absent: .some(nil)),
            JSON.Member("conclusion", GitHub.Reading.Text(), absent: .some(nil))
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Workflow.Run.Summary {
            let output = try object.parse(&input)
            return GitHub.Workflow.Run.Summary(
                id: .init(output.0),
                status: output.1.flatMap(GitHub.Workflow.Run.Status.init(rawValue:)),
                conclusion: output.2
            )
        }

        public func serialize(_ output: borrowing GitHub.Workflow.Run.Summary, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                (output.id.underlying, output.status?.rawValue, output.conclusion),
                into: &buffer
            )
        }
    }
}

extension GitHub.Workflow.Run.Summary: JSON.Coded {
    public static var coder: Coder { Coder() }
}

extension GitHub.Workflow.Run.Summary: GitHub.Listed {
    public static var member: String? { "workflow_runs" }
}
