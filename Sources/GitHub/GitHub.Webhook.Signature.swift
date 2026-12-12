import IETF_RFC_2104
public import IETF_RFC_9110

extension GitHub.Webhook {
    @frozen public struct Signature: Hashable, Sendable {
        public let text: String

        public init(of body: [UInt8], secret: String) {
            let digits = Array("0123456789abcdef".utf8)
            let code = Self.code(body, secret)
            self.text = "sha256=" + String(decoding: code.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 0x0F)]] }, as: UTF8.self)
        }

        public static func verifies(_ header: String, body: [UInt8], secret: String) -> Bool {
            GitHub.Webhook.verify(signature: header, expected: code(body, secret))
        }

        public func verifies(_ body: [UInt8], secret: String) -> Bool {
            Self.verifies(text, body: body, secret: secret)
        }

        static func code(_ body: [UInt8], _ secret: String) -> [UInt8] {
            IETF.RFC.`2104`.HMAC(.sha256).code(for: body, key: Array(secret.utf8))
        }
    }
}

extension GitHub.Webhook.Signature: LosslessStringConvertible {
    public init?(_ description: String) {
        guard GitHub.Webhook.parseSignature(description) != nil else { return nil }
        self.text = description
    }

    public var description: String { text }
}

extension GitHub.Webhook.Signature {
    public static var field: IETF.RFC.`9110`.Field.Name { .init(unchecked: GitHub.Webhook.signatureHeader) }
}
