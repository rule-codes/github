public import Coder
public import HTTP
public import HTTP_Router
import IETF_RFC_3339
public import IETF_RFC_9110
import Order

extension GitHub.User.Repositories {
    @frozen public struct Part: Sendable {
        public init() {}
    }
}

extension GitHub.User.Repositories.Part: Coding {
    public typealias Input = HTTP.Router.Request

    public typealias Output = GitHub.User.Repositories

    public typealias Buffer = HTTP.Router.Request

    public typealias Failure = HTTP.Router.Error

    @Coder.Builder<HTTP.Router.Request, HTTP.Router.Request>

    public var body: some HTTP.Router.`Protocol`<GitHub.User.Repositories> {
        Coder.Witness(HTTP.Router.Request.self, HTTP.Router.Request.self) {
            "user/repos"
            HTTP.Query.Field<GitHub.Repository.Visibility>.Optional("visibility")
            HTTP.Query.Field<String>.Optional("affiliation").map(
                to: { affiliation in affiliation },
                from: { affiliation throws(HTTP.Router.Error) -> String? in
                    if let affiliation {
                        let valid = affiliation.utf8.allSatisfy { byte in (byte >= 0x61 && byte <= 0x7A) || byte == 0x5F || byte == 0x2C }
                        guard !affiliation.isEmpty, valid else { throw .unprintable }
                    }
                    return affiliation
                }
            )
            HTTP.Query.Field<GitHub.User.Selection>.Optional("type")
            HTTP.Query.Field<GitHub.Repository.Sort>.Optional("sort")
            HTTP.Query.Field<String>.Optional("direction").map(
                to: { text throws(HTTP.Router.Error) -> Order.Direction? in
                    switch text {
                    case nil: nil
                    case "asc": .ascending
                    case "desc": .descending
                    default: throw .malformed
                    }
                },
                from: { direction -> String? in
                    switch direction {
                    case nil: nil
                    case .ascending: "asc"
                    case .descending: "desc"
                    }
                }
            )
            HTTP.Query.Field<GitHub.Page.Size>.Optional("per_page")
            HTTP.Query.Field<GitHub.Page.Number>.Optional("page")
            GitHub.Routing.time("since")
            GitHub.Routing.time("before")
        }
        .map(
            to: { (parts: Parts) in
                let window = parts.first.first
                let filters = window.first.first
                let kind = filters.first.first
                return GitHub.User.Repositories(
                    visibility: kind.first.first,
                    affiliation: kind.first.second,
                    type: kind.second,
                    sort: filters.first.second,
                    direction: filters.second,
                    page: window.second,
                    size: window.first.second,
                    since: parts.first.second,
                    before: parts.second
                )
            },
            from: { (repositories: borrowing GitHub.User.Repositories) -> Parts in
                let type = Pair(Pair(repositories.visibility, repositories.affiliation), repositories.type)
                let direction = Pair(Pair(type, repositories.sort), repositories.direction)
                let size = Pair(Pair(direction, repositories.size), repositories.page)
                return Pair(Pair(size, repositories.since), repositories.before)
            }
        )
    }
}

extension GitHub.User.Repositories.Part {
    typealias Parts = Pair<
        Pair<
            Pair<
                Pair<
                    Pair<
                        Pair<
                            Pair<Pair<GitHub.Repository.Visibility?, String?>, GitHub.User.Selection?>,
                            GitHub.Repository.Sort?
                        >,
                        Order.Direction?
                    >,
                    GitHub.Page.Size?
                >,
                GitHub.Page.Number?
            >,
            IETF.RFC.`3339`.DateTime?
        >,
        IETF.RFC.`3339`.DateTime?
    >
}

extension GitHub.User.Repositories: GitHub.Paged {
    public func page(_ number: GitHub.Page.Number, size: GitHub.Page.Size?) -> Self {
        Self(
            visibility: visibility,
            affiliation: affiliation,
            type: type,
            sort: sort,
            direction: direction,
            page: number,
            size: size ?? self.size,
            since: since,
            before: before
        )
    }
}
