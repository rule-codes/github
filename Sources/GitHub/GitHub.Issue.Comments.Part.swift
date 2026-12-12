public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110
import Tagged

extension GitHub.Issue.Comments {
    @frozen public struct Part: Sendable {
        public init() {}
    }
}

extension GitHub.Issue.Comments.Part: Coding {
    public typealias Input = HTTP.Router.Request

    public typealias Output = GitHub.Issue.Comments

    public typealias Buffer = HTTP.Router.Request

    public typealias Failure = HTTP.Router.Error

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Request) throws(HTTP.Router.Error) -> GitHub.Issue.Comments {
        let repository = try GitHub.Repository.Slug.Part().parse(&input)
        try GitHub.Routing.fixed("issues", &input)
        let number = try HTTP.Segment.Value<Int>().parse(&input)
        try GitHub.Routing.fixed("comments", &input)
        let since = try HTTP.Query.Field<String>.Optional("since").parse(&input)
        return .init(
            repository: repository,
            number: .init(number),
            since: try since.map { text throws(HTTP.Router.Error) in try GitHub.Routing.time(text) },
            page: try HTTP.Query.Field<GitHub.Page.Number>("page").parse(&input),
            size: try HTTP.Query.Field<GitHub.Page.Size>("per_page").parse(&input)
        )
    }

    public func serialize(_ output: GitHub.Issue.Comments, into buffer: inout HTTP.Router.Request) throws(HTTP.Router.Error) {
        try GitHub.Repository.Slug.Part().serialize(output.repository, into: &buffer)
        try GitHub.Routing.fixed("issues", into: &buffer)
        try HTTP.Segment.Value<Int>().serialize(output.number.underlying, into: &buffer)
        try GitHub.Routing.fixed("comments", into: &buffer)
        try HTTP.Query.Field<GitHub.Page.Size>("per_page").serialize(output.size, into: &buffer)
        try HTTP.Query.Field<GitHub.Page.Number>("page").serialize(output.page, into: &buffer)
        try HTTP.Query.Field<String>.Optional("since").serialize(output.since.map { "\($0)" }, into: &buffer)
    }
}

extension GitHub.Issue.Comments: GitHub.Paged {
    public func page(_ number: GitHub.Page.Number, size: GitHub.Page.Size?) -> Self {
        Self(repository: repository, number: self.number, since: since, page: number, size: size ?? self.size)
    }
}
