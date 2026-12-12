import Byte
public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110
import JSON

extension GitHub.Failure {
    @frozen public struct Refusal: Sendable {
        public init() {}
    }
}

extension GitHub.Failure.Refusal: Coding {
    public typealias Input = HTTP.Router.Response

    public typealias Output = GitHub.Failure

    public typealias Buffer = HTTP.Router.Response

    public typealias Failure = HTTP.Router.Error

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Response) throws(HTTP.Router.Error) -> GitHub.Failure {
        guard input.status.isClientError || input.status.isServerError else { throw .mismatch }
        let message: GitHub.Message?
        do throws(JSON.Error) {
            message = try input.content.map { content throws(JSON.Error) in try GitHub.Message.coder.parse(content.span) }
        } catch {
            message = nil
        }
        input.content = nil
        return .refused(message, input.status)
    }

    public func serialize(_ output: GitHub.Failure, into buffer: inout HTTP.Router.Response) throws(HTTP.Router.Error) {
        guard case .refused(let message, let status) = output else { throw .unprintable }
        buffer.status = status
        buffer.headers.remove(.contentType)
        guard let message else {
            buffer.content = nil
            return
        }
        try GitHub.Reading.write(message, with: GitHub.Message.coder, into: &buffer)
    }
}
