public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110

extension GitHub.Repository.Runs {
    @frozen public struct Part: Sendable {
        public init() {}
    }
}

extension GitHub.Repository.Runs.Part: Coding {
    public typealias Input = HTTP.Router.Request

    public typealias Output = GitHub.Repository.Runs

    public typealias Buffer = HTTP.Router.Request

    public typealias Failure = HTTP.Router.Error

    @Coder.Builder<HTTP.Router.Request, HTTP.Router.Request>

    public var body: some HTTP.Router.`Protocol`<GitHub.Repository.Runs> {
        Coder.Witness(HTTP.Router.Request.self, HTTP.Router.Request.self) {
            GitHub.Repository.Slug.Part()
            "actions/runs"
            HTTP.Query.Field<String>("branch")
            HTTP.Query.Field<GitHub.Page.Size>("per_page")
            HTTP.Query.Field<GitHub.Page.Number>("page")
        }
        .map(
            to: { parts in
                GitHub.Repository.Runs(
                    repository: parts.first.first.first,
                    branch: parts.first.first.second,
                    page: parts.second,
                    size: parts.first.second
                )
            },
            from: { runs in Pair(Pair(Pair(runs.repository, runs.branch), runs.size), runs.page) }
        )
    }
}

extension GitHub.Repository.Runs: GitHub.Paged {
    public func page(_ number: GitHub.Page.Number, size: GitHub.Page.Size?) -> Self {
        Self(repository: repository, branch: branch, page: number, size: size ?? self.size)
    }
}
