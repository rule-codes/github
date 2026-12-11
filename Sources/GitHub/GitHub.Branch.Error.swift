extension GitHub.Branch {
    // UNFROZEN: errors gain cases as the client grows.
    public enum Error: Swift.Error, Sendable, Equatable, Hashable {
        case transport
        case authentication
        case forbidden
        case notFound
        case unprocessable
        case rejected
        case malformedResponse
    }
}
