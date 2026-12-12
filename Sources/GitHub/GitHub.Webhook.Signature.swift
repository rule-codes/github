import IETF_RFC_2104
public import IETF_RFC_9110

extension GitHub.Webhook {
    @frozen public struct Signature: Hashable, Sendable {
        public let text: String

        public init(of body: [UInt8], secret: String) {
            let code = Self.code(body, secret)
            var text = "sha256="
            text.reserveCapacity(text.utf8.count + 2 * code.count)
            for byte in code {
                text.unicodeScalars.append(Unicode.Scalar(Self.hexadecimal(byte >> 4)))
                text.unicodeScalars.append(Unicode.Scalar(Self.hexadecimal(byte & 0x0F)))
            }
            self.text = text
        }

        public static func verifies(_ header: String, body: [UInt8], secret: String) -> Bool {
            GitHub.Webhook.verify(signature: header, expected: code(body, secret))
        }

        public func verifies(_ body: [UInt8], secret: String) -> Bool {
            Self.verifies(text, body: body, secret: secret)
        }

        private static func hexadecimal(_ nibble: UInt8) -> UInt8 {
            nibble < 10 ? UInt8(ascii: "0") + nibble : UInt8(ascii: "a") + nibble - 10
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
