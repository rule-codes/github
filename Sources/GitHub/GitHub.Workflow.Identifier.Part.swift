public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110

extension GitHub.Workflow.Identifier {
    @frozen public struct Part: Sendable {
        public init() {}
    }
}

extension GitHub.Workflow.Identifier.Part: Coding {
    public typealias Input = HTTP.Router.Request

    public typealias Output = GitHub.Workflow.Identifier

    public typealias Buffer = HTTP.Router.Request

    public typealias Failure = HTTP.Router.Error

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Request) throws(HTTP.Router.Error) -> GitHub.Workflow.Identifier {
        guard let identifier = GitHub.Workflow.Identifier(try GitHub.Routing.segment(&input)) else { throw .mismatch }
        return identifier
    }

    public func serialize(_ output: GitHub.Workflow.Identifier, into buffer: inout HTTP.Router.Request) throws(HTTP.Router.Error) {
        guard GitHub.Routing.safe(output.description, dots: true) else { throw .unprintable }
        try GitHub.Routing.segment(output.description, into: &buffer)
    }
}
