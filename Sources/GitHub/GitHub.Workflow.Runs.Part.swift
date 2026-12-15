public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110

extension GitHub.Workflow.Runs {
    @frozen public struct Part: Sendable {
        public init() {}
    }
}

extension GitHub.Workflow.Runs.Part: Coding {
    public typealias Input = HTTP.Router.Request

    public typealias Output = GitHub.Workflow.Runs

    public typealias Buffer = HTTP.Router.Request

    public typealias Failure = HTTP.Router.Error

    @Coder.Builder<HTTP.Router.Request, HTTP.Router.Request>

    public var body: some HTTP.Router.`Protocol`<GitHub.Workflow.Runs> {
        Coder.Witness(HTTP.Router.Request.self, HTTP.Router.Request.self) {
            GitHub.Repository.Slug.Part()
            "actions/workflows"
            GitHub.Workflow.Identifier.Part()
            "runs"
            HTTP.Query.Field<GitHub.Page.Size>("per_page")
            HTTP.Query.Field<GitHub.Page.Number>("page")
        }
        .map(
            to: { parts in
                GitHub.Workflow.Runs(
                    repository: parts.first.first.first,
                    workflow: parts.first.first.second,
                    page: parts.second,
                    size: parts.first.second
                )
            },
            from: { runs in Pair(Pair(Pair(runs.repository, runs.workflow), runs.size), runs.page) }
        )
    }
}

extension GitHub.Workflow.Runs: GitHub.Paged {
    public func page(_ number: GitHub.Page.Number, size: GitHub.Page.Size?) -> Self {
        Self(repository: repository, workflow: workflow, page: number, size: size ?? self.size)
    }
}
