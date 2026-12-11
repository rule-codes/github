extension GitHub.Workflow.Run.Job.Log {
    // UNFROZEN: errors gain cases as the client grows.
    public enum Error: Swift.Error, Sendable, Equatable, Hashable {
        case transport
        case authentication
        case forbidden
        case notFound
        case rejected
        case malformedResponse
    }
}
