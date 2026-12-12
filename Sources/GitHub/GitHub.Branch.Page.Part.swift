public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110
import Tagged

extension GitHub.Branch.Page {
    @frozen public struct Part: Sendable {
        public init() {}
    }
}

extension GitHub.Branch.Page.Part: Coding {
    public typealias Input = HTTP.Router.Request

    public typealias Output = GitHub.Branch.Page

    public typealias Buffer = HTTP.Router.Request

    public typealias Failure = HTTP.Router.Error

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Request) throws(HTTP.Router.Error) -> GitHub.Branch.Page {
        let repository = try GitHub.Repository.Slug.Part().parse(&input)
        try GitHub.Routing.fixed("branches", &input)
        return .init(
            repository: repository,
            page: try HTTP.Query.Field<GitHub.Page.Number>("page").parse(&input),
            size: try HTTP.Query.Field<GitHub.Page.Size>("per_page").parse(&input)
        )
    }

    public func serialize(_ output: GitHub.Branch.Page, into buffer: inout HTTP.Router.Request) throws(HTTP.Router.Error) {
        try GitHub.Repository.Slug.Part().serialize(output.repository, into: &buffer)
        try GitHub.Routing.fixed("branches", into: &buffer)
        try HTTP.Query.Field<GitHub.Page.Size>("per_page").serialize(output.size, into: &buffer)
        try HTTP.Query.Field<GitHub.Page.Number>("page").serialize(output.page, into: &buffer)
    }
}

extension GitHub.Branch.Page: GitHub.Paged {
    public func page(_ number: GitHub.Page.Number, size: GitHub.Page.Size?) -> Self {
        Self(repository: repository, page: number, size: size ?? self.size)
    }
}
