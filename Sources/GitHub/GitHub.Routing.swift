import HTTP
import HTTP_Router
import IETF_RFC_3339
import IETF_RFC_9110

extension GitHub {
    enum Routing {}
}

extension GitHub.Routing {
    static func segment(_ input: inout HTTP.Router.Request) throws(HTTP.Router.Error) -> String {
        let segment = try HTTP.Segment.Value<String>().parse(&input)
        guard !segment.isEmpty, segment != ".", segment != ".." else { throw .mismatch }
        return segment
    }

    static func segment(_ text: String, into buffer: inout HTTP.Router.Request) throws(HTTP.Router.Error) {
        guard !text.isEmpty, text != ".", text != ".." else { throw .unprintable }
        try HTTP.Segment.Value<String>().serialize(text, into: &buffer)
    }

    static func fixed(_ segments: String, _ input: inout HTTP.Router.Request) throws(HTTP.Router.Error) {
        try HTTP.Segments(segments).parse(&input)
    }

    static func fixed(_ segments: String, into buffer: inout HTTP.Router.Request) throws(HTTP.Router.Error) {
        try HTTP.Segments(segments).serialize((), into: &buffer)
    }

    static func names(_ text: String) -> [String]? {
        let segments = text.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
        guard !segments.isEmpty, segments.allSatisfy({ !$0.isEmpty && $0 != "." && $0 != ".." }) else { return nil }
        return segments
    }
}

extension GitHub.Routing {
    static func time(_ text: String) throws(HTTP.Router.Error) -> IETF.RFC.`3339`.DateTime {
        do throws(IETF.RFC.`3339`.DateTime.Error) {
            return try IETF.RFC.`3339`.DateTime(text)
        } catch {
            throw .malformed
        }
    }
}

extension GitHub.Routing {
    static func safe(_ text: String, dots: Bool) -> Bool {
        !text.isEmpty
            && text.utf8.allSatisfy { byte in
                (byte >= 0x30 && byte <= 0x39) || ((byte | 0x20) >= 0x61 && (byte | 0x20) <= 0x7A) || byte == 0x2D
                    || (dots && (byte == 0x2E || byte == 0x5F))
            }
    }
}
