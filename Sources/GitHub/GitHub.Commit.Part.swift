public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110
import Tagged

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

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Request) throws(HTTP.Router.Error) -> GitHub.Commit.Reference {
        var segments = [try GitHub.Routing.segment(&input)]
        while true {
            do throws(HTTP.Router.Error) {
                segments.append(try GitHub.Routing.segment(&input))
            } catch {
                break
            }
        }
        return .init(segments.joined(separator: "/"))
    }

    public func serialize(_ output: GitHub.Commit.Reference, into buffer: inout HTTP.Router.Request) throws(HTTP.Router.Error) {
        guard
            let segments = GitHub.Routing.names(output.underlying),
            segments.allSatisfy({ GitHub.Routing.safe($0, dots: true) })
        else { throw .unprintable }
        for segment in segments {
            try GitHub.Routing.segment(segment, into: &buffer)
        }
    }
}
