extension GitHub.Workflow.Dispatch {
    @frozen public enum Error: Swift.Error, Sendable, Equatable, Hashable {
        case transport
        case authentication
        case forbidden
        case notFound
        case unprocessable
        case rejected
    }
}
