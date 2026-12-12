#if HTTPClient
    public import GitHub
    public import HTTP
    public import HTTP_Client

    extension GitHub.Issue.Client {
        public init(http: HTTP.Client, token: String) {
            let github = GitHub.API.legacy(http, token: token)
            typealias Failure = Either<Async.Lifecycle.Error, GitHub.Issue.Error>
            self.init(
                open: { (request: GitHub.Issue.Create) async throws(Failure) -> GitHub.Issue.Summary in
                    guard let github else { throw .right(.transport) }
                    do throws(GitHub.Failure) {
                        return try await github.issues.open(
                            request.repository,
                            .init(title: request.title, body: request.body, labels: request.labels)
                        )
                    } catch {
                        throw error.issue
                    }
                },
                comment: { (request: GitHub.Issue.Comment) async throws(Failure) in
                    guard let github else { throw .right(.transport) }
                    do throws(GitHub.Failure) {
                        try await github.issues.comment(request.repository, number: request.number, .init(body: request.body))
                    } catch {
                        throw error.issue
                    }
                },
                update: { (request: GitHub.Issue.Update) async throws(Failure) in
                    guard let github else { throw .right(.transport) }
                    do throws(GitHub.Failure) {
                        try await github.issues.update(request.repository, number: request.number, .init(state: request.state))
                    } catch {
                        throw error.issue
                    }
                },
                comments: { (request: GitHub.Issue.Comments) async throws(Failure) -> [GitHub.Issue.Comments.Entry] in
                    guard let github else { throw .right(.transport) }
                    var entries: [GitHub.Issue.Comments.Entry] = []
                    var next: GitHub.Issue.Comments? = request
                    var pages = 0
                    while let page = next, pages < 10 {
                        let list: GitHub.List<GitHub.Issue.Comments, GitHub.Issue.Comments.Entry>
                        do throws(GitHub.Failure) {
                            list = try await github.issues.comments(page)
                        } catch {
                            throw error.issue
                        }
                        entries += list.items
                        next = list.next(after: page)
                        pages += 1
                    }
                    return entries
                }
            )
        }
    }
#endif
