public import Coder
public import HTTP
public import HTTP_Router
import HTTP_Router_JSON
public import IETF_RFC_9110
import JSON

extension GitHub.Owner.Repositories {
    @frozen public struct Part: Sendable {
        public init() {}
    }
}

extension GitHub.Owner.Repositories.Part: Coding {
    public typealias Input = HTTP.Router.Request

    public typealias Output = GitHub.Owner.Repositories

    public typealias Buffer = HTTP.Router.Request

    public typealias Failure = HTTP.Router.Error

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Request) throws(HTTP.Router.Error) -> GitHub.Owner.Repositories {
        guard let content = input.content else { throw .mismatch }
        let json: JSON
        do throws(JSON.Error) {
            json = try JSON.parse(content)
        } catch {
            throw .mismatch
        }
        guard json["query"].isString, String(json["query"]) == GitHub.Owner.Repositories.query else { throw .mismatch }
        return try HTTP.Body.json(GitHub.Owner.Repositories.self).parse(&input)
    }

    public func serialize(_ output: GitHub.Owner.Repositories, into buffer: inout HTTP.Router.Request) throws(HTTP.Router.Error) {
        try HTTP.Body.json(GitHub.Owner.Repositories.self).serialize(output, into: &buffer)
    }
}
