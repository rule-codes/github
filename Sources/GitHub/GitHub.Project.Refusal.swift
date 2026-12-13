public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110
import JSON

extension GitHub.Project {
    @frozen public struct Refusal: Sendable {
        public init() {}
    }
}

extension GitHub.Project.Refusal: Coding {
    public typealias Input = HTTP.Router.Response

    public typealias Output = GitHub.Failure

    public typealias Buffer = HTTP.Router.Response

    public typealias Failure = HTTP.Router.Error

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Response) throws(HTTP.Router.Error) -> GitHub.Failure {
        var attempt = input
        do throws(HTTP.Router.Error) {
            let refused = try GitHub.Failure.Refusal().parse(&attempt)
            input = attempt
            return refused
        } catch {
            guard error == .mismatch else { throw error }
        }
        let json: JSON
        do throws(HTTP.Router.Error) {
            json = try GitHub.Reading.json(input)
        } catch {
            throw .mismatch
        }
        guard let errors = json["errors"].array, !errors.isEmpty else { throw .mismatch }
        let messages = errors.map { error in
            GitHub.Message(message: String(error["message"]), type: error["type"].isString ? String(error["type"]) : nil)
        }
        input.content = nil
        return .query(messages)
    }

    public func serialize(_ output: GitHub.Failure, into buffer: inout HTTP.Router.Response) throws(HTTP.Router.Error) {
        guard case .query(let messages) = output else {
            try GitHub.Failure.Refusal().serialize(output, into: &buffer)
            return
        }
        buffer.status = .ok
        try GitHub.Reading.write(messages, with: JSON.Object(JSON.Member("errors", JSON.Array(GitHub.Message.coder))), into: &buffer)
    }
}
