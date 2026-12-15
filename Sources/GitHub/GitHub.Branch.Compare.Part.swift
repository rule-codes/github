public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110

extension GitHub.Branch.Compare {
    @frozen public struct Part: Sendable {
        public init() {}
    }
}

extension GitHub.Branch.Compare.Part: Coding {
    public typealias Input = HTTP.Router.Request

    public typealias Output = GitHub.Branch.Compare

    public typealias Buffer = HTTP.Router.Request

    public typealias Failure = HTTP.Router.Error

    @Coder.Builder<HTTP.Router.Request, HTTP.Router.Request>

    public var body: some HTTP.Router.`Protocol`<GitHub.Branch.Compare> {
        Coder.Witness(HTTP.Router.Request.self, HTTP.Router.Request.self) {
            GitHub.Repository.Slug.Part()
            "compare"
            GitHub.Branch.Part()
            HTTP.Query.Field<Int>.Optional("per_page").map(to: { _ in () }, from: { 1 })
        }
        .map(
            to: { parts throws(HTTP.Router.Error) -> GitHub.Branch.Compare in
                let range = parts.second.underlying
                guard let dots = range.firstRange(of: "...") else { throw .mismatch }
                let base = String(range[..<dots.lowerBound])
                let head = String(range[dots.upperBound...])
                guard GitHub.Routing.names(base) != nil, GitHub.Routing.names(head) != nil else { throw .mismatch }
                return GitHub.Branch.Compare(repository: parts.first, base: .init(base), head: .init(head))
            },
            from: { compare throws(HTTP.Router.Error) -> Pair<GitHub.Repository.Slug, GitHub.Branch.Name> in
                guard GitHub.Routing.names(compare.base.underlying) != nil, !compare.base.underlying.contains("...") else {
                    throw .unprintable
                }
                return Pair(compare.repository, .init(compare.base.underlying + "..." + compare.head.underlying))
            }
        )
    }
}
