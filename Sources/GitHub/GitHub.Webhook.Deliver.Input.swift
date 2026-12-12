extension GitHub.Webhook.Deliver.Input {
    public var body: [UInt8] { Array(payload.utf8) }

    public func verify(secret: String) throws(GitHub.Webhook.Failure) {
        guard signature.verifies(body, secret: secret) else { throw .mismatch }
    }

    public func push(secret: String) throws(GitHub.Webhook.Failure) -> GitHub.Webhook.Push {
        try verify(secret: secret)
        guard event == .push, let push = GitHub.Webhook.Push(body) else { throw .unreadable }
        return push
    }

    public func run(secret: String) throws(GitHub.Webhook.Failure) -> GitHub.Webhook.Run {
        try verify(secret: secret)
        guard event == .run, let run = GitHub.Webhook.Run(body) else { throw .unreadable }
        return run
    }

    public func issue(secret: String) throws(GitHub.Webhook.Failure) -> GitHub.Webhook.Issue {
        try verify(secret: secret)
        guard event == .issues, let issue = GitHub.Webhook.Issue(body) else { throw .unreadable }
        return issue
    }
}
