import Byte
import Email
import HTTP
import HTTP_Router
import IETF_RFC_3339
import IETF_RFC_3986
import IETF_RFC_9110
import JSON

extension GitHub {
    enum Reading {}
}

extension GitHub.Reading {
    static func text(_ json: JSON) throws(JSON.Error) -> String {
        guard json.isString else { throw .typeMismatch(expected: "string", got: GitHub.Reading.kind(json)) }
        return String(json)
    }

    static func optional(_ json: JSON) throws(JSON.Error) -> String? {
        json.isNull ? nil : try text(json)
    }

    static func count(_ json: JSON) throws(JSON.Error) -> UInt64 {
        guard let value = Int64(json).flatMap(UInt64.init(exactly:)) else {
            throw .typeMismatch(expected: "count", got: GitHub.Reading.kind(json))
        }
        return value
    }

    static func integer(_ json: JSON) throws(JSON.Error) -> Int {
        guard let value = Int(json) else { throw .typeMismatch(expected: "integer", got: GitHub.Reading.kind(json)) }
        return value
    }

    static func flag(_ json: JSON) throws(JSON.Error) -> Bool {
        guard let value = Bool(json) else { throw .typeMismatch(expected: "bool", got: GitHub.Reading.kind(json)) }
        return value
    }

    static func uri(_ json: JSON) throws(JSON.Error) -> IETF.RFC.`3986`.URI {
        let text = try text(json)
        do throws(IETF.RFC.`3986`.Error) {
            return try IETF.RFC.`3986`.URI(text)
        } catch {
            throw .typeMismatch(expected: "URI", got: text)
        }
    }

    static func time(_ json: JSON) throws(JSON.Error) -> IETF.RFC.`3339`.DateTime {
        let text = try text(json)
        do throws(IETF.RFC.`3339`.DateTime.Error) {
            return try IETF.RFC.`3339`.DateTime(text)
        } catch {
            throw .typeMismatch(expected: "RFC 3339 time", got: text)
        }
    }

    static func moment(_ json: JSON) throws(JSON.Error) -> IETF.RFC.`3339`.DateTime? {
        guard json.isString, !String(json).isEmpty else { return nil }
        return try time(json)
    }

    static func array(_ json: JSON) throws(JSON.Error) -> [JSON] {
        guard let elements = json.array else { throw .typeMismatch(expected: "array", got: GitHub.Reading.kind(json)) }
        return elements
    }

    static func number(_ value: UInt64) -> JSON {
        .number(value)
    }

    static func string(_ value: String?) -> JSON {
        value.map { JSON.string($0) } ?? .null
    }

    static func string(_ value: some CustomStringConvertible) -> JSON {
        .string(value.description)
    }

    static func write(_ value: some JSON.Serializable, into buffer: inout HTTP.Router.Response) throws(HTTP.Router.Error) {
        try write(type(of: value).serialize(value), into: &buffer)
    }

    static func write(_ json: JSON, into buffer: inout HTTP.Router.Response) throws(HTTP.Router.Error) {
        let field: HTTP.Field
        do throws(HTTP.Field.Error) {
            field = try HTTP.Field(contentType: .json)
        } catch {
            throw .unprintable
        }
        buffer.headers.remove(.contentType)
        buffer.headers.append(field)
        buffer.content = json.serialize(as: [UInt8].self).map(Byte.init(bitPattern:))
    }

    static func json(_ response: HTTP.Router.Response) throws(HTTP.Router.Error) -> JSON {
        guard let content = response.content else { throw .malformed }
        do throws(JSON.Error) {
            return try JSON.parse(content)
        } catch {
            throw .malformed
        }
    }
}

extension GitHub.Reading {
    static func kind(_ json: JSON) -> String {
        if json.isNull { return "null" }
        if json.isBool { return "bool" }
        if json.isNumber { return "number" }
        if json.isString { return "string" }
        if json.isArray { return "array" }
        return "object"
    }
}

extension GitHub.Reading {
    static func address(_ json: JSON) throws(JSON.Error) -> Email.Address {
        let text = try text(json)
        do {
            return try Email.Address(text)
        } catch {
            throw .typeMismatch(expected: "email address", got: text)
        }
    }
}
