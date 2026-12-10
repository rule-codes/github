extension GitHub.Page {
    @frozen public enum Error: Swift.Error, Sendable, Equatable, Hashable {
        case transport
        case authentication
        case forbidden
        case rejected
        case malformedResponse
    }
}
