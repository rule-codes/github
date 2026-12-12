public import Coder
public import HTTP
public import HTTP_Router
import IETF_RFC_3986
public import IETF_RFC_9110
import JSON

extension GitHub.OAuth.Exchange {
    @frozen public struct Refusal: Sendable {
        public init() {}
    }
}

extension GitHub.OAuth.Exchange.Refusal: Coding {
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
        guard let json = try? GitHub.Reading.json(input), json["error"].isString else { throw .mismatch }
        let uri = json["error_uri"].isString ? try? IETF.RFC.`3986`.URI(String(json["error_uri"])) : nil
        input.content = nil
        return .denied(
            .init(error: String(json["error"]), detail: json["error_description"].isString ? String(json["error_description"]) : nil, uri: uri)
        )
    }

    public func serialize(_ output: GitHub.Failure, into buffer: inout HTTP.Router.Response) throws(HTTP.Router.Error) {
        guard case .denied(let denial) = output else {
            try GitHub.Failure.Refusal().serialize(output, into: &buffer)
            return
        }
        var members: [(String, JSON)] = [("error", .string(denial.error))]
        if let detail = denial.detail { members.append(("error_description", .string(detail))) }
        if let uri = denial.uri { members.append(("error_uri", .string("\(uri)"))) }
        buffer.status = .ok
        try GitHub.Reading.write(.object(members), into: &buffer)
    }
}
