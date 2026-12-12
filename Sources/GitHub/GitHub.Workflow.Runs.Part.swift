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

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Request) throws(HTTP.Router.Error) -> GitHub.Workflow.Runs {
        let repository = try GitHub.Repository.Slug.Part().parse(&input)
        try GitHub.Routing.fixed("actions/workflows", &input)
        let workflow = try GitHub.Workflow.Identifier.Part().parse(&input)
        try GitHub.Routing.fixed("runs", &input)
        return .init(
            repository: repository,
            workflow: workflow,
            page: try HTTP.Query.Field<GitHub.Page.Number>("page").parse(&input),
            size: try HTTP.Query.Field<GitHub.Page.Size>("per_page").parse(&input)
        )
    }

    public func serialize(_ output: GitHub.Workflow.Runs, into buffer: inout HTTP.Router.Request) throws(HTTP.Router.Error) {
        try GitHub.Repository.Slug.Part().serialize(output.repository, into: &buffer)
        try GitHub.Routing.fixed("actions/workflows", into: &buffer)
        try GitHub.Workflow.Identifier.Part().serialize(output.workflow, into: &buffer)
        try GitHub.Routing.fixed("runs", into: &buffer)
        try HTTP.Query.Field<GitHub.Page.Size>("per_page").serialize(output.size, into: &buffer)
        try HTTP.Query.Field<GitHub.Page.Number>("page").serialize(output.page, into: &buffer)
    }
}

extension GitHub.Workflow.Runs: GitHub.Paged {
    public func page(_ number: GitHub.Page.Number, size: GitHub.Page.Size?) -> Self {
        Self(repository: repository, workflow: workflow, page: number, size: size ?? self.size)
    }
}
