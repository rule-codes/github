public import GitHub
import IETF_RFC_2104

extension GitHub.Webhook {
    @frozen public struct Signature: Equatable, Sendable {
        public let text: String

        public init(of body: [UInt8], secret: String) {
            let digits = Array("0123456789abcdef".utf8)
            let code = Self.code(body, secret)
            self.text = "sha256=" + String(decoding: code.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 0x0F)]] }, as: UTF8.self)
        }

        public static func verifies(_ header: String, body: [UInt8], secret: String) -> Bool {
            GitHub.Webhook.verify(signature: header, expected: code(body, secret))
        }

        static func code(_ body: [UInt8], _ secret: String) -> [UInt8] {
            IETF.RFC.`2104`.HMAC(.sha256).code(for: body, key: Array(secret.utf8))
        }
    }
}
