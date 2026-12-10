public import GitHub
import JSON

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
            conclusion: String(run["conclusion"])
        )
    }
}
