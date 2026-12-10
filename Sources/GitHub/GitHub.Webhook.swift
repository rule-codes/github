extension GitHub {
    /// GitHub webhook signature verification (`X-Hub-Signature-256`) and typed event payloads.
    public enum Webhook {
        public static let signatureHeader = "X-Hub-Signature-256"
        public static let eventHeader = "X-GitHub-Event"

        /// Decodes a `sha256=<64-hex-chars>` header value into its 32-byte digest.
        public static func parseSignature(_ header: String) -> [UInt8]? {
            let prefix = "sha256="
            guard header.hasPrefix(prefix) else { return nil }
            let hex = Array(header.dropFirst(prefix.count).utf8)
            guard hex.count == 64 else { return nil }
            var out: [UInt8] = []
            out.reserveCapacity(32)
            var index = 0
            while index < 64 {
                guard let hi = hexValue(hex[index]), let lo = hexValue(hex[index + 1]) else {
                    return nil
                }
                out.append((hi << 4) | lo)
                index += 2
            }
            return out
        }

        /// Constant-time comparison of `header` (`sha256=<hex>`) against `expected` 32-byte HMAC-SHA256 digest.
        public static func verify(signature header: String, expected: [UInt8]) -> Bool {
            guard let actual = parseSignature(header), actual.count == expected.count else {
                return false
            }
            var diff: UInt8 = 0
            for index in 0..<actual.count {
                diff |= actual[index] ^ expected[index]
            }
            return diff == 0
        }

        /// A typed GitHub `push` webhook event payload.
        public struct Push: Equatable, Hashable, Sendable {
            public let ref: String
            public let after: String
            public let repository: GitHub.Repository.Slug

            public init(ref: String, after: String, repository: GitHub.Repository.Slug) {
                self.ref = ref
                self.after = after
                self.repository = repository
            }
        }

        private static func hexValue(_ byte: UInt8) -> UInt8? {
            switch byte {
            case UInt8(ascii: "0")...UInt8(ascii: "9"): byte - UInt8(ascii: "0")
            case UInt8(ascii: "a")...UInt8(ascii: "f"): byte - UInt8(ascii: "a") + 10
            case UInt8(ascii: "A")...UInt8(ascii: "F"): byte - UInt8(ascii: "A") + 10
            default: nil
            }
        }
    }
}
