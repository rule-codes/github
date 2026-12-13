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

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Request) throws(HTTP.Router.Error) -> GitHub.Repository.Path {
        var segments = [try GitHub.Routing.segment(&input)]
        while true {
            do throws(HTTP.Router.Error) {
                segments.append(try GitHub.Routing.segment(&input))
            } catch {
                break
            }
        }
        guard let path = GitHub.Repository.Path(segments: segments) else { throw .mismatch }
        return path
    }

    public func serialize(_ output: GitHub.Repository.Path, into buffer: inout HTTP.Router.Request) throws(HTTP.Router.Error) {
        for segment in output.segments {
            try GitHub.Routing.segment(segment, into: &buffer)
        }
    }
}
