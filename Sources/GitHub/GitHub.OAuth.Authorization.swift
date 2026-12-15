public import IETF_RFC_3986
public import IETF_RFC_7636

extension GitHub.OAuth {
    // UNFROZEN: an OAuth request that may gain parameters.
    public struct Authorization: Equatable, Hashable, Sendable {
        public let client: String
        public let redirect: IETF.RFC.`3986`.URI
        public let scopes: [String]
        public let state: String
        public let challenge: IETF.RFC.`7636`.Code.Challenge?

        public init(
            client: String,
            redirect: IETF.RFC.`3986`.URI,
            scopes: [String],
            state: String,
            challenge: IETF.RFC.`7636`.Code.Challenge? = nil
        ) {
            self.client = client
            self.redirect = redirect
            self.scopes = scopes
            self.state = state
            self.challenge = challenge
        }
    }
}

extension GitHub.OAuth.Authorization {
    public var address: IETF.RFC.`3986`.URI {
        get throws(IETF.RFC.`3986`.Error) {
            let pairs = [
                ("client_id", client),
                ("redirect_uri", "\(redirect)"),
                ("scope", scopes.joined(separator: " ")),
                ("state", state),
            ]
            let query = (pairs + (challenge?.parameters.map { ($0.name, $0.value) } ?? []))
                .map { $0.0 + "=" + Self.escaped($0.1) }
                .joined(separator: "&")
            return try IETF.RFC.`3986`.URI("https://github.com/login/oauth/authorize?" + query)
        }
    }

    static func escaped(_ text: String) -> String {
        let digits = Array("0123456789ABCDEF".utf8)
        var bytes: [UInt8] = []
        for byte in text.utf8 {
            let unreserved =
                (byte >= 0x30 && byte <= 0x39) || ((byte | 0x20) >= 0x61 && (byte | 0x20) <= 0x7A)
                || byte == 0x2D || byte == 0x2E || byte == 0x5F || byte == 0x7E
            if unreserved {
                bytes.append(byte)
            } else {
                bytes += [0x25, digits[Int(byte >> 4)], digits[Int(byte & 0x0F)]]
            }
        }
        return String(decoding: bytes, as: UTF8.self)
    }
}
