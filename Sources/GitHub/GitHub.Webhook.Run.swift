extension GitHub.Webhook {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Run: Equatable, Hashable, Sendable {
        public let action: String
        public let repository: GitHub.Repository.Slug
        public let `private`: Bool
        public let id: GitHub.Workflow.Run.ID
        public let workflow: String
        public let address: String
        public let branch: String
        public let head: String
        public let event: String
        public let conclusion: String

        public init(
            action: String,
            repository: GitHub.Repository.Slug,
            private: Bool,
            id: GitHub.Workflow.Run.ID,
            workflow: String,
            address: String,
            branch: String,
            head: String,
            event: String,
            conclusion: String
        ) {
            self.action = action
            self.repository = repository
            self.private = `private`
            self.id = id
            self.workflow = workflow
            self.address = address
            self.branch = branch
            self.head = head
            self.event = event
            self.conclusion = conclusion
        }
    }
}
