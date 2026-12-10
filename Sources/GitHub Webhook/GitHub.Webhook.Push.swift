public import GitHub
import JSON

extension GitHub.Webhook.Push {
    public init?(_ body: [UInt8]) {
        guard let json = GitHub.Webhook.json(body), let repository = GitHub.Webhook.repository(json) else { return nil }
        self.init(
            ref: String(json["ref"]),
            after: String(json["after"]),
            repository: repository,
            private: Bool(json["repository"]["private"]) ?? true,
            branch: String(json["repository"]["default_branch"])
        )
    }
}
