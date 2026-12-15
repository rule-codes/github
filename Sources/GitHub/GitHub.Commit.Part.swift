public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110

extension GitHub.Commit {
    @frozen public struct Part: Sendable {
        public init() {}
    }
}

extension GitHub.Commit.Part: Coding {
    public typealias Input = HTTP.Router.Request

    public typealias Output = GitHub.Commit.Reference

    public typealias Buffer = HTTP.Router.Request

    public typealias Failure = HTTP.Router.Error

    @Coder.Builder<HTTP.Router.Request, HTTP.Router.Request>

    public var body: some HTTP.Router.`Protocol`<GitHub.Commit.Reference> {
        GitHub.Routing.names.map(to: { GitHub.Commit.Reference($0) }, from: { $0.underlying })
    }
}
