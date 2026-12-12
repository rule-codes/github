#if HTTPClient
    public import GitHub
    public import HTTP
    public import HTTP_Client
    import Tagged

    extension GitHub.Workflow.Run.Client {
        public init(http: HTTP.Client, token: String) {
            let github = GitHub.API.legacy(http, token: token)
            typealias Failure = Either<Async.Lifecycle.Error, GitHub.Workflow.Run.Error>
            self.init { (repository: GitHub.Repository.Slug, run: GitHub.Workflow.Run.ID) async throws(Failure) -> GitHub.Workflow.Run.Summary in
                guard let github else { throw .right(.transport) }
                do throws(GitHub.Failure) {
                    return try await github.workflows.summary(repository, run: run.underlying)
                } catch {
                    throw error.run
                }
            }
        }
    }
#endif
