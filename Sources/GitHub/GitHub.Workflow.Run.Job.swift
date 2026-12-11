public import IETF_RFC_3339

extension GitHub.Workflow.Run {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Job: Equatable, Hashable, Sendable {
        public let id: UInt64?
        public let name: String
        public let queued: IETF.RFC.`3339`.DateTime?
        public let started: IETF.RFC.`3339`.DateTime?
        public let completed: IETF.RFC.`3339`.DateTime?
        public let conclusion: Conclusion?
        public let runner: String?

        public init(
            id: UInt64? = nil,
            name: String,
            queued: IETF.RFC.`3339`.DateTime? = nil,
            started: IETF.RFC.`3339`.DateTime? = nil,
            completed: IETF.RFC.`3339`.DateTime? = nil,
            conclusion: Conclusion? = nil,
            runner: String? = nil
        ) {
            self.id = id
            self.name = name
            self.queued = queued
            self.started = started
            self.completed = completed
            self.conclusion = conclusion
            self.runner = runner
        }
    }
}
