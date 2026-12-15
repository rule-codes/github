public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110

extension GitHub.Workflow.Run.Jobs {
    @frozen public struct Part: Sendable {
        public init() {}
    }
}

extension GitHub.Workflow.Run.Jobs.Part: Coding {
    public typealias Input = HTTP.Router.Request

    public typealias Output = GitHub.Workflow.Run.Jobs

    public typealias Buffer = HTTP.Router.Request

    public typealias Failure = HTTP.Router.Error

    @Coder.Builder<HTTP.Router.Request, HTTP.Router.Request>

    public var body: some HTTP.Router.`Protocol`<GitHub.Workflow.Run.Jobs> {
        Coder.Witness(HTTP.Router.Request.self, HTTP.Router.Request.self) {
            GitHub.Repository.Slug.Part()
            "actions/runs"
            HTTP.Segment.Value<UInt64>()
            "jobs"
            HTTP.Query.Field<GitHub.Page.Size>("per_page")
            HTTP.Query.Field<GitHub.Page.Number>("page")
        }
        .map(
            to: { parts in
                GitHub.Workflow.Run.Jobs(
                    repository: parts.first.first.first,
                    run: .init(parts.first.first.second),
                    page: parts.second,
                    size: parts.first.second
                )
            },
            from: { jobs in Pair(Pair(Pair(jobs.repository, jobs.run.underlying), jobs.size), jobs.page) }
        )
    }
}

extension GitHub.Workflow.Run.Jobs: GitHub.Paged {
    public func page(_ number: GitHub.Page.Number, size: GitHub.Page.Size?) -> Self {
        Self(repository: repository, run: run, page: number, size: size ?? self.size)
    }
}
