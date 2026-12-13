import Byte
import Cardinal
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
    static func count(_ value: Int) throws(JSON.Error) -> Cardinal {
        do throws(Cardinal.Error) {
            return try Cardinal(value)
        } catch {
            throw .typeMismatch(expected: "count", got: "\(value)")
        }
    }

    static func uri(_ text: String) throws(JSON.Error) -> IETF.RFC.`3986`.URI {
        do throws(IETF.RFC.`3986`.Error) {
            return try IETF.RFC.`3986`.URI(text)
        } catch {
            throw .typeMismatch(expected: "URI", got: text)
        }
    }

    static func uri(_ text: String?) throws(JSON.Error) -> IETF.RFC.`3986`.URI? {
        guard let text else { return nil }
        return try uri(text)
    }

    static func time(_ text: String) throws(JSON.Error) -> IETF.RFC.`3339`.DateTime {
        do throws(IETF.RFC.`3339`.DateTime.Error) {
            return try IETF.RFC.`3339`.DateTime(text)
        } catch {
            throw .typeMismatch(expected: "RFC 3339 time", got: text)
        }
    }

    static func moment(_ text: String?) throws(JSON.Error) -> IETF.RFC.`3339`.DateTime? {
        guard let text, !text.isEmpty else { return nil }
        return try time(text)
    }

    static func address(_ text: String) throws(JSON.Error) -> Email.Address {
        do {
            return try Email.Address(text)
        } catch {
            throw .typeMismatch(expected: "email address", got: text)
        }
    }

    static func text(_ value: some CustomStringConvertible) -> String {
        value.description
    }
}

extension GitHub.Reading {
    static func write<Coder: JSON.Coding>(
        _ value: Coder.Output,
        with coder: Coder,
        into buffer: inout HTTP.Router.Response
    ) throws(HTTP.Router.Error) {
        var bytes: [UInt8] = []
        do throws(JSON.Error) {
            try coder.serialize(value, into: &bytes)
        } catch {
            throw .unprintable
        }
        try write(bytes, into: &buffer)
    }

    static func write(_ json: JSON, into buffer: inout HTTP.Router.Response) throws(HTTP.Router.Error) {
        try write(json.serialize(as: [UInt8].self), into: &buffer)
    }

    static func write(_ bytes: [UInt8], into buffer: inout HTTP.Router.Response) throws(HTTP.Router.Error) {
        let field: HTTP.Field
        do throws(HTTP.Field.Error) {
            field = try HTTP.Field(contentType: .json)
        } catch {
            throw .unprintable
        }
        buffer.headers.remove(.contentType)
        buffer.headers.append(field)
        buffer.content = bytes.map(Byte.init(bitPattern:))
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
