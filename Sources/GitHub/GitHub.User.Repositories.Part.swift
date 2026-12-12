public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110
import Order
import Tagged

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

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Request) throws(HTTP.Router.Error) -> GitHub.User.Repositories {
        try GitHub.Routing.fixed("user/repos", &input)
        let direction = try HTTP.Query.Field<String>.Optional("direction").parse(&input)
        let since = try HTTP.Query.Field<String>.Optional("since").parse(&input)
        let before = try HTTP.Query.Field<String>.Optional("before").parse(&input)
        return .init(
            visibility: try HTTP.Query.Field<GitHub.Repository.Visibility>.Optional("visibility").parse(&input),
            affiliation: try HTTP.Query.Field<String>.Optional("affiliation").parse(&input),
            type: try HTTP.Query.Field<GitHub.User.Selection>.Optional("type").parse(&input),
            sort: try HTTP.Query.Field<GitHub.Repository.Sort>.Optional("sort").parse(&input),
            direction: try direction.map { text throws(HTTP.Router.Error) in
                switch text {
                case "asc": .ascending
                case "desc": .descending
                default: throw .malformed
                }
            },
            page: try HTTP.Query.Field<GitHub.Page.Number>.Optional("page").parse(&input),
            size: try HTTP.Query.Field<GitHub.Page.Size>.Optional("per_page").parse(&input),
            since: try since.map { text throws(HTTP.Router.Error) in try GitHub.Routing.time(text) },
            before: try before.map { text throws(HTTP.Router.Error) in try GitHub.Routing.time(text) }
        )
    }

    public func serialize(_ output: GitHub.User.Repositories, into buffer: inout HTTP.Router.Request) throws(HTTP.Router.Error) {
        try GitHub.Routing.fixed("user/repos", into: &buffer)
        try HTTP.Query.Field<GitHub.Repository.Visibility>.Optional("visibility").serialize(output.visibility, into: &buffer)
        if let affiliation = output.affiliation {
            let valid = affiliation.utf8.allSatisfy { byte in (byte >= 0x61 && byte <= 0x7A) || byte == 0x5F || byte == 0x2C }
            guard !affiliation.isEmpty, valid else { throw .unprintable }
        }
        try HTTP.Query.Field<String>.Optional("affiliation").serialize(output.affiliation, into: &buffer)
        try HTTP.Query.Field<GitHub.User.Selection>.Optional("type").serialize(output.type, into: &buffer)
        try HTTP.Query.Field<GitHub.Repository.Sort>.Optional("sort").serialize(output.sort, into: &buffer)
        let direction = output.direction.map { direction in
            switch direction {
            case .ascending: "asc"
            case .descending: "desc"
            }
        }
        try HTTP.Query.Field<String>.Optional("direction").serialize(direction, into: &buffer)
        try HTTP.Query.Field<GitHub.Page.Size>.Optional("per_page").serialize(output.size, into: &buffer)
        try HTTP.Query.Field<GitHub.Page.Number>.Optional("page").serialize(output.page, into: &buffer)
        try HTTP.Query.Field<String>.Optional("since").serialize(output.since.map { "\($0)" }, into: &buffer)
        try HTTP.Query.Field<String>.Optional("before").serialize(output.before.map { "\($0)" }, into: &buffer)
    }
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
