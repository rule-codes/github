public import Coder
public import HTTP
public import HTTP_Router
import IETF_RFC_3986
import IETF_RFC_8288
public import IETF_RFC_9110
import JSON

extension GitHub.List {
    @frozen public struct Reply: Sendable {
        public init() {}
    }
}

extension GitHub.List.Reply: Coding {
    public typealias Input = HTTP.Router.Response

    public typealias Output = GitHub.List<Request, Item>

    public typealias Buffer = HTTP.Router.Response

    public typealias Failure = HTTP.Router.Error

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Response) throws(HTTP.Router.Error) -> GitHub.List<Request, Item> {
        guard let content = input.content else { throw .malformed }
        let items: [Item]
        do throws(JSON.Error) {
            let elements = JSON.Array(Item.coder)
            items =
                if let member = Item.member {
                    try JSON.Object(JSON.Member(member, elements)).parse(content.span)
                } else {
                    try elements.parse(content.span)
                }
        } catch {
            throw .malformed
        }
        let next = try Self.next(input.headers)
        input.content = nil
        return .init(items: items, next: next)
    }

    public func serialize(_ output: GitHub.List<Request, Item>, into buffer: inout HTTP.Router.Response) throws(HTTP.Router.Error) {
        let elements = JSON.Array(Item.coder)
        if let member = Item.member {
            try GitHub.Reading.write(output.items, with: JSON.Object(JSON.Member(member, elements)), into: &buffer)
        } else {
            try GitHub.Reading.write(output.items, with: elements, into: &buffer)
        }
        buffer.headers.remove(Self.link)
        guard let next = output.next else { return }
        var query = "page=\(next.number)"
        if let size = next.size { query += "&per_page=\(size)" }
        do throws(IETF.RFC.`9110`.Field.Error) {
            buffer.headers.append(IETF.RFC.`9110`.Field(name: Self.link, value: try .init("<https://api.github.com/?\(query)>; rel=\"next\"")))
        } catch {
            throw .unprintable
        }
    }
}

extension GitHub.List.Reply {
    static var link: IETF.RFC.`9110`.Field.Name { .init(unchecked: "Link") }

    static func next(_ headers: IETF.RFC.`9110`.Message.Headers) throws(HTTP.Router.Error) -> GitHub.Page.Link? {
        let links: [IETF.RFC.`8288`.Link]
        do throws(IETF.RFC.`8288`.Link.Parse.Error) {
            links = try IETF.RFC.`8288`.Link.Parse()(headers)
        } catch {
            throw .malformed
        }
        guard let link = links.first(where: { $0.relations.contains(.next) }) else { return nil }
        guard
            let query = link.target.query,
            let number = query.first(for: "page").flatMap({ GitHub.Page.Number($0) })
        else { throw .malformed }
        guard let value = query.first(for: "per_page") else { return .init(number: number) }
        guard let size = GitHub.Page.Size(value) else { throw .malformed }
        return .init(number: number, size: size)
    }
}
