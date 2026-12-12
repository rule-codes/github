extension GitHub.Webhook {
    @frozen public enum Failure: Swift.Error, Hashable, Sendable {
        case mismatch
        case unreadable
    }
}
