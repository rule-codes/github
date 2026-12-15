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

    @Coder.Builder<HTTP.Router.Request, HTTP.Router.Request>

    public var body: some HTTP.Router.`Protocol`<GitHub.Workflow.Identifier> {
        GitHub.Routing.name { GitHub.Routing.safe($0, dots: true) }.map(
            to: { text throws(HTTP.Router.Error) -> GitHub.Workflow.Identifier in
                guard let identifier = GitHub.Workflow.Identifier(text) else { throw .mismatch }
                return identifier
            },
            from: { identifier in identifier.description }
        )
    }
}
