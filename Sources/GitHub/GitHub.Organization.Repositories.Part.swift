public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110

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

    @Coder.Builder<HTTP.Router.Request, HTTP.Router.Request>

    public var body: some HTTP.Router.`Protocol`<GitHub.Organization.Repositories> {
        Coder.Witness(HTTP.Router.Request.self, HTTP.Router.Request.self) {
            "orgs"
            GitHub.Routing.name()
            "repos"
            HTTP.Query.Field<GitHub.Organization.Selection>("type")
            HTTP.Query.Field<GitHub.Page.Size>("per_page")
            HTTP.Query.Field<GitHub.Page.Number>("page")
        }
        .map(
            to: { parts in
                GitHub.Organization.Repositories(
                    organization: .init(parts.first.first.first),
                    type: parts.first.first.second,
                    page: parts.second,
                    size: parts.first.second
                )
            },
            from: { repositories in
                Pair(Pair(Pair(repositories.organization.underlying, repositories.type), repositories.size), repositories.page)
            }
        )
    }
}

extension GitHub.Organization.Repositories: GitHub.Paged {
    public func page(_ number: GitHub.Page.Number, size: GitHub.Page.Size?) -> Self {
        Self(organization: organization, type: type, page: number, size: size ?? self.size)
    }
}
