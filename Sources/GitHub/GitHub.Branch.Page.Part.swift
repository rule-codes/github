public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110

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

    @Coder.Builder<HTTP.Router.Request, HTTP.Router.Request>

    public var body: some HTTP.Router.`Protocol`<GitHub.Branch.Page> {
        Coder.Witness(HTTP.Router.Request.self, HTTP.Router.Request.self) {
            GitHub.Repository.Slug.Part()
            "branches"
            HTTP.Query.Field<GitHub.Page.Size>("per_page")
            HTTP.Query.Field<GitHub.Page.Number>("page")
        }
        .map(
            to: { parts in GitHub.Branch.Page(repository: parts.first.first, page: parts.second, size: parts.first.second) },
            from: { page in Pair(Pair(page.repository, page.size), page.page) }
        )
    }
}

extension GitHub.Branch.Page: GitHub.Paged {
    public func page(_ number: GitHub.Page.Number, size: GitHub.Page.Size?) -> Self {
        Self(repository: repository, page: number, size: size ?? self.size)
    }
}
