public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110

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

    @Coder.Builder<HTTP.Router.Request, HTTP.Router.Request>

    public var body: some HTTP.Router.`Protocol`<GitHub.Repository.Stargazers> {
        Coder.Witness(HTTP.Router.Request.self, HTTP.Router.Request.self) {
            GitHub.Repository.Slug.Part()
            "stargazers"
            HTTP.Query.Field<GitHub.Page.Size>.Optional("per_page")
            HTTP.Query.Field<GitHub.Page.Number>.Optional("page")
        }
        .map(
            to: { parts in
                GitHub.Repository.Stargazers(
                    owner: .init(parts.first.first.owner.underlying),
                    repository: parts.first.first.name,
                    page: parts.second,
                    size: parts.first.second
                )
            },
            from: { stargazers in
                Pair(Pair(GitHub.Repository.Slug(owner: stargazers.owner, name: stargazers.repository), stargazers.size), stargazers.page)
            }
        )
    }
}

extension GitHub.Repository.Stargazers: GitHub.Paged {
    public func page(_ number: GitHub.Page.Number, size: GitHub.Page.Size?) -> Self {
        Self(owner: owner, repository: repository, page: number, size: size ?? self.size)
    }
}
