#if HTTPClient
    public import GitHub
    public import HTTP
    public import HTTP_Client

    extension GitHub.Branch.Client {
        public init(http: HTTP.Client, token: String) {
            let github = GitHub.API.legacy(http, token: token)
            typealias Failure = Either<Async.Lifecycle.Error, GitHub.Branch.Error>
            self.init(
                list: { (repository: GitHub.Repository.Slug) async throws(Failure) -> [GitHub.Branch.Summary] in
                    guard let github else { throw .right(.transport) }
                    var branches: [GitHub.Branch.Summary] = []
                    var request: GitHub.Branch.Page? = .init(repository: repository)
                    var pages = 0
                    while let page = request, pages < 10 {
                        let list: GitHub.List<GitHub.Branch.Page, GitHub.Branch.Summary>
                        do throws(GitHub.Failure) {
                            list = try await github.branches.list(page)
                        } catch {
                            throw error.branch
                        }
                        branches += list.items
                        request = list.next(after: page)
                        pages += 1
                    }
                    return branches
                },
                head: { (request: GitHub.Branch.Reference) async throws(Failure) -> GitHub.Branch.Head in
                    guard let github else { throw .right(.transport) }
                    do throws(GitHub.Failure) {
                        return try await github.branches.head(request.repository, name: request.name)
                    } catch {
                        throw error.branch
                    }
                },
                compare: { (request: GitHub.Branch.Compare) async throws(Failure) -> GitHub.Branch.Comparison in
                    guard let github else { throw .right(.transport) }
                    do throws(GitHub.Failure) {
                        return try await github.branches.compare(request)
                    } catch {
                        throw error.branch
                    }
                },
                delete: { (request: GitHub.Branch.Reference) async throws(Failure) in
                    guard let github else { throw .right(.transport) }
                    do throws(GitHub.Failure) {
                        try await github.branches.delete(request.repository, name: request.name)
                    } catch {
                        throw error.branch
                    }
                }
            )
        }
    }
#endif
