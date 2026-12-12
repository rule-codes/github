public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110
import Tagged

extension GitHub.Organization.Repositories {
    @frozen public struct Part: Sendable {
        public init() {}
    }
}

extension GitHub.Organization.Repositories.Part: Coding {
    public typealias Input = HTTP.Router.Request

    public typealias Output = GitHub.Organization.Repositories

    public typealias Buffer = HTTP.Router.Request

    public typealias Failure = HTTP.Router.Error

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Request) throws(HTTP.Router.Error) -> GitHub.Organization.Repositories {
        try GitHub.Routing.fixed("orgs", &input)
        let organization = try GitHub.Routing.segment(&input)
        try GitHub.Routing.fixed("repos", &input)
        return .init(
            organization: .init(organization),
            type: try HTTP.Query.Field<GitHub.Organization.Selection>("type").parse(&input),
            page: try HTTP.Query.Field<GitHub.Page.Number>("page").parse(&input),
            size: try HTTP.Query.Field<GitHub.Page.Size>("per_page").parse(&input)
        )
    }

    public func serialize(_ output: GitHub.Organization.Repositories, into buffer: inout HTTP.Router.Request) throws(HTTP.Router.Error) {
        try GitHub.Routing.fixed("orgs", into: &buffer)
        try GitHub.Routing.segment(output.organization.underlying, into: &buffer)
        try GitHub.Routing.fixed("repos", into: &buffer)
        try HTTP.Query.Field<GitHub.Organization.Selection>("type").serialize(output.type, into: &buffer)
        try HTTP.Query.Field<GitHub.Page.Size>("per_page").serialize(output.size, into: &buffer)
        try HTTP.Query.Field<GitHub.Page.Number>("page").serialize(output.page, into: &buffer)
    }
}

extension GitHub.Organization.Repositories: GitHub.Paged {
    public func page(_ number: GitHub.Page.Number, size: GitHub.Page.Size?) -> Self {
        Self(organization: organization, type: type, page: number, size: size ?? self.size)
    }
}
