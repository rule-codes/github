public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110

extension GitHub.Repository.Slug {
    @frozen public struct Part: Sendable {
        public init() {}
    }
}

extension GitHub.Repository.Slug.Part: Coding {
    public typealias Input = HTTP.Router.Request

    public typealias Output = GitHub.Repository.Slug

    public typealias Buffer = HTTP.Router.Request

    public typealias Failure = HTTP.Router.Error

    @Coder.Builder<HTTP.Router.Request, HTTP.Router.Request>

    public var body: some HTTP.Router.`Protocol`<GitHub.Repository.Slug> {
        Coder.Witness(HTTP.Router.Request.self, HTTP.Router.Request.self) {
            GitHub.Routing.name { GitHub.Routing.safe($0, dots: false) }
            GitHub.Routing.name { GitHub.Routing.safe($0, dots: true) }
        }
        .map(
            to: { parts in GitHub.Repository.Slug(owner: .init(parts.first), name: .init(parts.second)) },
            from: { slug in Pair(slug.owner.underlying, slug.name.underlying) }
        )
    }
}
