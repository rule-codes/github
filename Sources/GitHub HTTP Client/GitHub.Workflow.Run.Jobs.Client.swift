#if HTTPClient
    public import GitHub
    public import HTTP
    public import HTTP_Client

    extension GitHub.Workflow.Run.Jobs.Client {
        public init(http: HTTP.Client, token: String) {
            let github = GitHub.API.legacy(http, token: token)
            self.init {
                (
                    request: GitHub.Workflow.Run.Jobs
                ) async throws(Either<
                    Async.Lifecycle.Error, GitHub.Page.Error
                >) -> GitHub.Traversal.Page<GitHub.Workflow.Run.Jobs, GitHub.Workflow.Run.Job> in
                guard let github else { throw .right(.transport) }
                do throws(GitHub.Failure) {
                    let list = try await github.workflows.jobs(request)
                    return .init(elements: list.items, next: list.next(after: request))
                } catch {
                    throw error.page
                }
            }
        }
    }
#endif
