public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110
import Tagged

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

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Request) throws(HTTP.Router.Error) -> GitHub.Workflow.Run.Jobs {
        let repository = try GitHub.Repository.Slug.Part().parse(&input)
        try GitHub.Routing.fixed("actions/runs", &input)
        let run = try HTTP.Segment.Value<UInt64>().parse(&input)
        try GitHub.Routing.fixed("jobs", &input)
        return .init(
            repository: repository,
            run: .init(run),
            page: try HTTP.Query.Field<GitHub.Page.Number>("page").parse(&input),
            size: try HTTP.Query.Field<GitHub.Page.Size>("per_page").parse(&input)
        )
    }

    public func serialize(_ output: GitHub.Workflow.Run.Jobs, into buffer: inout HTTP.Router.Request) throws(HTTP.Router.Error) {
        try GitHub.Repository.Slug.Part().serialize(output.repository, into: &buffer)
        try GitHub.Routing.fixed("actions/runs", into: &buffer)
        try HTTP.Segment.Value<UInt64>().serialize(output.run.underlying, into: &buffer)
        try GitHub.Routing.fixed("jobs", into: &buffer)
        try HTTP.Query.Field<GitHub.Page.Size>("per_page").serialize(output.size, into: &buffer)
        try HTTP.Query.Field<GitHub.Page.Number>("page").serialize(output.page, into: &buffer)
    }
}

extension GitHub.Workflow.Run.Jobs: GitHub.Paged {
    public func page(_ number: GitHub.Page.Number, size: GitHub.Page.Size?) -> Self {
        Self(repository: repository, run: run, page: number, size: size ?? self.size)
    }
}
