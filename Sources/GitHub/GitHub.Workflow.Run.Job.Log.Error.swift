extension GitHub.Workflow.Run.Job.Log {
    @frozen public enum Error: Swift.Error, Sendable, Equatable, Hashable {
        case transport
        case authentication
        case forbidden
        case notFound
        case rejected
        case malformedResponse
    }
}
