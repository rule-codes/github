public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110
import Tagged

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

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Request) throws(HTTP.Router.Error) -> GitHub.Branch.Compare {
        let repository = try GitHub.Repository.Slug.Part().parse(&input)
        try GitHub.Routing.fixed("compare", &input)
        let range = try GitHub.Branch.Part().parse(&input).underlying
        _ = try HTTP.Query.Field<Int>.Optional("per_page").parse(&input)
        guard let dots = range.firstRange(of: "...") else { throw .mismatch }
        let base = String(range[..<dots.lowerBound])
        let head = String(range[dots.upperBound...])
        guard GitHub.Routing.names(base) != nil, GitHub.Routing.names(head) != nil else { throw .mismatch }
        return .init(repository: repository, base: .init(base), head: .init(head))
    }

    public func serialize(_ output: GitHub.Branch.Compare, into buffer: inout HTTP.Router.Request) throws(HTTP.Router.Error) {
        guard GitHub.Routing.names(output.base.underlying) != nil, !output.base.underlying.contains("...") else { throw .unprintable }
        try GitHub.Repository.Slug.Part().serialize(output.repository, into: &buffer)
        try GitHub.Routing.fixed("compare", into: &buffer)
        try GitHub.Branch.Part().serialize(.init(output.base.underlying + "..." + output.head.underlying), into: &buffer)
        try HTTP.Query.Field<Int>("per_page").serialize(1, into: &buffer)
    }
}
