#if HTTPClient
    public import GitHub
    public import HTTP
    public import HTTP_Client

    extension GitHub.Workflow.Dispatch.Client {
        public init(http: HTTP.Client, token: String) {
            let github = GitHub.API.legacy(http, token: token)
            self.init { (request: GitHub.Workflow.Dispatch) async throws(Either<Async.Lifecycle.Error, GitHub.Workflow.Dispatch.Error>) in
                guard let github, !request.ref.isEmpty else { throw .right(.transport) }
                do throws(GitHub.Failure) {
                    try await github.workflows.dispatch(
                        request.repository,
                        workflow: request.workflow,
                        .init(ref: request.ref, inputs: request.inputs)
                    )
                } catch {
                    throw error.dispatch
                }
            }
        }
    }
#endif
