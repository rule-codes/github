#if HTTPClient
    public import GitHub
    public import HTTP
    public import HTTP_Client

    extension GitHub.Organization.Repositories.Client {
        public init(http: HTTP.Client, token: String) {
            let github = GitHub.API.legacy(http, token: token)
            self.init {
                (
                    request: GitHub.Organization.Repositories
                ) async throws(Either<
                    Async.Lifecycle.Error, GitHub.Page.Error
                >) -> GitHub.Traversal.Page<GitHub.Organization.Repositories, GitHub.Repository.Summary> in
                guard let github else { throw .right(.transport) }
                do throws(GitHub.Failure) {
                    let list = try await github.organizations.repositories(request)
                    return .init(elements: list.items, next: list.next(after: request))
                } catch {
                    throw error.page
                }
            }
        }
    }
#endif
