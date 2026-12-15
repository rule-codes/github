public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110

extension GitHub.Repository.Path {
    @frozen public struct Part: Sendable {
        public init() {}
    }
}

extension GitHub.Repository.Path.Part: Coding {
    public typealias Input = HTTP.Router.Request

    public typealias Output = GitHub.Repository.Path

    public typealias Buffer = HTTP.Router.Request

    public typealias Failure = HTTP.Router.Error

    @Coder.Builder<HTTP.Router.Request, HTTP.Router.Request>

    public var body: some HTTP.Router.`Protocol`<GitHub.Repository.Path> {
        HTTP.Segments.Value<String>().map(
            to: { segments throws(HTTP.Router.Error) -> GitHub.Repository.Path in
                guard let path = GitHub.Repository.Path(segments: segments) else { throw .mismatch }
                return path
            },
            from: { path in path.segments }
        )
    }
}
