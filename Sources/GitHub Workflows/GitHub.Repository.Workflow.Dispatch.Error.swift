extension GitHub.Repository.Workflow.Dispatch {
    public enum Error: Swift.Error, Sendable, Equatable, Hashable {
        /// The request was not sent or no answer came.
        case transport
        /// GitHub answered 401: the token is missing, wrong or expired.
        case authentication
        /// GitHub answered 403: the token may not start workflows in the repository, or a rate limit was hit.
        case forbidden
        /// GitHub answered 404: the repository or the workflow does not exist, or the token cannot see it.
        case notFound
        /// GitHub answered 422: the workflow has no `workflow_dispatch` trigger, or the ref or an input is wrong.
        case unprocessable
        /// GitHub answered with another status outside 2xx.
        case rejected
    }
}
