import JSON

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
        public let title: String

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
            conclusion: String,
            title: String = ""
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
            self.title = title
        }
    }
}

extension GitHub.Webhook.Run {
    public init?(_ body: [UInt8]) {
        guard let json = GitHub.Webhook.json(body) else { return nil }
        let run = json["workflow_run"]
        guard let repository = GitHub.Webhook.repository(json) else { return nil }
        let head = String(run["head_sha"])
        let workflow = String(run["name"])
        guard let id = Int64(run["id"]).flatMap({ UInt64(exactly: $0) }), !workflow.isEmpty, head.utf8.count == 40 || head.utf8.count == 64,
            head.utf8.allSatisfy({ ($0 >= 0x30 && $0 <= 0x39) || ($0 >= 0x61 && $0 <= 0x66) })
        else { return nil }
        self.init(
            action: String(json["action"]),
            repository: repository,
            private: Bool(json["repository"]["private"]) ?? true,
            id: .init(id),
            workflow: workflow,
            address: String(run["html_url"]),
            branch: String(run["head_branch"]),
            head: head,
            event: String(run["event"]),
            conclusion: String(run["conclusion"]),
            title: String(run["display_title"])
        )
    }
}
