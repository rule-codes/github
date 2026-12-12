public import HTTP
public import HTTP_Router
public import HTTP_Router_Interface
public import IETF_RFC_9110
public import Interface
import JSON

extension GitHub {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    @frozen public struct Webhook: Webhook.Interface, Sendable {
        public protocol Interface {
            func deliver(
                _ payload: String,
                signature: GitHub.Webhook.Signature,
                event: GitHub.Webhook.Event
            ) async throws(GitHub.Failure)
        }
    }
}

extension GitHub.Webhook: HTTP.Interface {}

extension GitHub.Webhook {
    public static let signatureHeader = "X-Hub-Signature-256"
    public static let eventHeader = "X-GitHub-Event"

    public static func parseSignature(_ header: String) -> [UInt8]? {
        var out: [UInt8] = []
        out.reserveCapacity(32)
        guard hexadecimal(header, { out.append($0) }) else { return nil }
        return out
    }

    public static func verify(signature header: String, expected: [UInt8]) -> Bool {
        guard expected.count == 32 else { return false }
        var diff: UInt8 = 0
        var index = 0
        guard
            hexadecimal(
                header,
                { byte in
                    diff |= byte ^ expected[index]
                    index += 1
                }
            )
        else { return false }
        return diff == 0
    }

    static func isSignature(_ header: String) -> Bool {
        hexadecimal(header, { _ in })
    }

    private static func hexadecimal(_ header: String, _ byte: (UInt8) -> Void) -> Bool {
        let prefix = "sha256="
        guard header.hasPrefix(prefix) else { return false }
        let hex = header.utf8.dropFirst(prefix.utf8.count)
        guard hex.count == 64 else { return false }
        var position = hex.startIndex
        while position != hex.endIndex {
            let next = hex.index(after: position)
            guard let hi = digit(hex[position]), let lo = digit(hex[next]) else { return false }
            byte((hi << 4) | lo)
            position = hex.index(after: next)
        }
        return true
    }

    private static func digit(_ byte: UInt8) -> UInt8? {
        switch byte {
        case UInt8(ascii: "0")...UInt8(ascii: "9"): byte - UInt8(ascii: "0")
        case UInt8(ascii: "a")...UInt8(ascii: "f"): byte - UInt8(ascii: "a") + 10
        case UInt8(ascii: "A")...UInt8(ascii: "F"): byte - UInt8(ascii: "A") + 10
        default: nil
        }
    }
}

extension GitHub.Webhook {
    static func json(_ body: [UInt8]) -> JSON? {
        do throws(JSON.Error) {
            return try JSON.parse(String(decoding: body, as: UTF8.self))
        } catch {
            return nil
        }
    }

    static func repository(_ json: JSON) -> GitHub.Repository.Slug? {
        let name = String(json["repository"]["full_name"])
        let parts = name.split(separator: "/", omittingEmptySubsequences: false)
        guard parts.count == 2, parts.allSatisfy(segment), parts[1] != ".", parts[1] != ".." else { return nil }
        return GitHub.Repository.Slug(name)
    }

    static func segment(_ text: Substring) -> Bool {
        !text.isEmpty
            && text.utf8.allSatisfy { byte in
                (byte >= 0x30 && byte <= 0x39) || ((byte | 0x20) >= 0x61 && (byte | 0x20) <= 0x7A) || byte == 0x2D || byte == 0x2E
                    || byte == 0x5F
            }
    }
}

extension GitHub.Webhook {
    public static let path = "/webhook"

    public static func answer(_ request: HTTP.Router.Request, with implementation: GitHub.Webhook) async -> HTTP.Router.Response {
        guard request.method == .post else { return .init(status: .methodNotAllowed) }
        let mounted = HTTP.Router.Request(method: request.method, target: .init(unchecked: path), headers: request.headers, content: request.content)
        return await HTTP.answer(mounted, with: implementation)
    }
}
