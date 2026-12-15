public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110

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

    @Coder.Builder<HTTP.Router.Request, HTTP.Router.Request>

    public var body: some HTTP.Router.`Protocol`<GitHub.Issue.Comments> {
        Coder.Witness(HTTP.Router.Request.self, HTTP.Router.Request.self) {
            GitHub.Repository.Slug.Part()
            "issues"
            HTTP.Segment.Value<Int>()
            "comments"
            HTTP.Query.Field<GitHub.Page.Size>("per_page")
            HTTP.Query.Field<GitHub.Page.Number>("page")
            GitHub.Routing.time("since")
        }
        .map(
            to: { parts in
                GitHub.Issue.Comments(
                    repository: parts.first.first.first.first,
                    number: .init(parts.first.first.first.second),
                    since: parts.second,
                    page: parts.first.second,
                    size: parts.first.first.second
                )
            },
            from: { comments in
                Pair(Pair(Pair(Pair(comments.repository, comments.number.underlying), comments.size), comments.page), comments.since)
            }
        )
    }
}

extension GitHub.Issue.Comments: GitHub.Paged {
    public func page(_ number: GitHub.Page.Number, size: GitHub.Page.Size?) -> Self {
        Self(repository: repository, number: self.number, since: since, page: number, size: size ?? self.size)
    }
}
