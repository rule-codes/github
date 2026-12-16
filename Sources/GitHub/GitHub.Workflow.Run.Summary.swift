extension GitHub.Workflow.Run {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Summary: Equatable, Hashable, Sendable {
        public let id: GitHub.Workflow.Run.ID
        public let status: Status?
        public let conclusion: String?
        public let head: String?
        public let workflow: UInt64?
        public let event: String?

        public init(
            id: GitHub.Workflow.Run.ID,
            status: Status?,
            conclusion: String? = nil,
            head: String? = nil,
            workflow: UInt64? = nil,
            event: String? = nil
        ) {
            self.id = id
            self.status = status
            self.conclusion = conclusion
            self.head = head
            self.workflow = workflow
            self.event = event
        }
    }
}

extension GitHub.Workflow.Run.Summary {
    public var completed: Bool { status == .completed }
}
