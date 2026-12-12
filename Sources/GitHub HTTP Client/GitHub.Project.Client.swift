#if HTTPClient
    public import GitHub
    public import HTTP
    public import HTTP_Client

    extension GitHub.Project.Client {
        public init(http: HTTP.Client, token: String) {
            let github = GitHub.API.legacy(http, token: token)
            self.init { (request: GitHub.Project.AddItem) async throws(Either<Async.Lifecycle.Error, GitHub.Project.Error>) -> GitHub.Project.Item in
                guard let github else { throw .right(.transport("the request could not be written")) }
                do throws(GitHub.Failure) {
                    return try await github.projects.add(request)
                } catch {
                    throw error.project
                }
            }
        }
    }
#endif
