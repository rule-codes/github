public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110
import Tagged

extension GitHub.Repository.Stargazers {
    @frozen public struct Part: Sendable {
        public init() {}
    }
}

extension GitHub.Repository.Stargazers.Part: Coding {
    public typealias Input = HTTP.Router.Request

    public typealias Output = GitHub.Repository.Stargazers

    public typealias Buffer = HTTP.Router.Request

    public typealias Failure = HTTP.Router.Error

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Request) throws(HTTP.Router.Error) -> GitHub.Repository.Stargazers {
        let slug = try GitHub.Repository.Slug.Part().parse(&input)
        try GitHub.Routing.fixed("stargazers", &input)
        return .init(
            owner: .init(slug.owner.underlying),
            repository: slug.name,
            page: try HTTP.Query.Field<GitHub.Page.Number>.Optional("page").parse(&input),
            size: try HTTP.Query.Field<GitHub.Page.Size>.Optional("per_page").parse(&input)
        )
    }

    public func serialize(_ output: GitHub.Repository.Stargazers, into buffer: inout HTTP.Router.Request) throws(HTTP.Router.Error) {
        try GitHub.Repository.Slug.Part().serialize(.init(owner: output.owner, name: output.repository), into: &buffer)
        try GitHub.Routing.fixed("stargazers", into: &buffer)
        try HTTP.Query.Field<GitHub.Page.Size>.Optional("per_page").serialize(output.size, into: &buffer)
        try HTTP.Query.Field<GitHub.Page.Number>.Optional("page").serialize(output.page, into: &buffer)
    }
}

extension GitHub.Repository.Stargazers: GitHub.Paged {
    public func page(_ number: GitHub.Page.Number, size: GitHub.Page.Size?) -> Self {
        Self(owner: owner, repository: repository, page: number, size: size ?? self.size)
    }
}
