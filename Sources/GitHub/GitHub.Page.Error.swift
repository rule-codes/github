extension GitHub.Page {
    /// Why one page of a listing was not read.
    public enum Error: Swift.Error, Sendable, Equatable, Hashable {
        /// The request was not sent or no answer came.
        case transport
        /// GitHub answered 401: the token is missing, wrong or expired.
        case authentication
        /// GitHub answered 403: the token may not read the listing, or a rate limit was hit.
        case forbidden
        /// GitHub answered with another status outside 2xx.
        case rejected
        case malformedResponse
    }
}
