import JSON

extension GitHub.Webhook {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Issue: Equatable, Hashable, Sendable {
        public let action: String
        public let repository: GitHub.Repository.Slug
        public let node: String
        public let number: UInt64

        public init(action: String, repository: GitHub.Repository.Slug, node: String, number: UInt64) {
            self.action = action
            self.repository = repository
            self.node = node
            self.number = number
        }
    }
}

extension GitHub.Webhook.Issue {
    public init?(_ body: [UInt8]) {
        guard let json = GitHub.Webhook.json(body), let repository = GitHub.Webhook.repository(json) else { return nil }
        let node = String(json["issue"]["node_id"])
        guard let number = Int64(json["issue"]["number"]).flatMap({ UInt64(exactly: $0) }), !node.isEmpty,
            node.utf8.allSatisfy({
                ($0 >= 0x30 && $0 <= 0x39) || ($0 >= 0x41 && $0 <= 0x5A) || ($0 >= 0x61 && $0 <= 0x7A) || $0 == 0x5F || $0 == 0x2D
                    || $0 == 0x3D
            })
        else { return nil }
        self.init(action: String(json["action"]), repository: repository, node: node, number: number)
    }
}
