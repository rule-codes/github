public import Email

extension GitHub.User {
    @frozen public struct Email: Equatable, Hashable, Sendable {
        public let email: Email::Email.Address
        public let primary: Bool
        public let verified: Bool
        public let visibility: String?

        public init(
            email: Email::Email.Address,
            primary: Bool,
            verified: Bool,
            visibility: String?
        ) {
            self.email = email
            self.primary = primary
            self.verified = verified
            self.visibility = visibility
        }
    }
}
