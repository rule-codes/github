import JSON

extension GitHub.Webhook {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Push: Equatable, Hashable, Sendable {
        public let ref: String
        public let after: String
        public let repository: GitHub.Repository.Slug
        public let `private`: Bool
        public let branch: String

        public init(ref: String, after: String, repository: GitHub.Repository.Slug, private: Bool, branch: String) {
            self.ref = ref
            self.after = after
            self.repository = repository
            self.private = `private`
            self.branch = branch
        }
    }
}

extension GitHub.Webhook.Push {
    public var isDefault: Bool { !branch.isEmpty && ref == "refs/heads/\(branch)" }
}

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
