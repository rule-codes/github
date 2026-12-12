public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110
import Tagged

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

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Request) throws(HTTP.Router.Error) -> GitHub.Repository.Slug {
        let owner = try GitHub.Routing.segment(&input)
        let name = try GitHub.Routing.segment(&input)
        return .init(owner: .init(owner), name: .init(name))
    }

    public func serialize(_ output: GitHub.Repository.Slug, into buffer: inout HTTP.Router.Request) throws(HTTP.Router.Error) {
        guard
            GitHub.Routing.safe(output.owner.underlying, dots: false),
            GitHub.Routing.safe(output.name.underlying, dots: true)
        else { throw .unprintable }
        try GitHub.Routing.segment(output.owner.underlying, into: &buffer)
        try GitHub.Routing.segment(output.name.underlying, into: &buffer)
    }
}
