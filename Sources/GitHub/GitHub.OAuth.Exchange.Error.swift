public import IETF_RFC_3986

extension GitHub.OAuth.Exchange {
    /// GitHub's refusal of an exchange: its `error`, `error_description` and `error_uri`.
    public struct Error: Equatable, Swift::Error, Sendable {
        public let error: String
        public let detail: String?
        public let uri: IETF.RFC.`3986`.URI?

        public init(error: String, detail: String?, uri: IETF.RFC.`3986`.URI?) {
            self.error = error
            self.detail = detail
            self.uri = uri
        }
    }
}
