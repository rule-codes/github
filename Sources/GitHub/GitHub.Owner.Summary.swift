public import IETF_RFC_3986

extension GitHub.Owner {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Summary: Equatable, Hashable, Sendable {
        public let id: ID
        public let login: Login
        public let node: String
        public let avatar: IETF.RFC.`3986`.URI
        public let gravatar: String
        public let url: IETF.RFC.`3986`.URI
        public let html: IETF.RFC.`3986`.URI
        public let type: String
        public let isSiteAdmin: Bool

        public init(
            id: ID,
            login: Login,
            node: String,
            avatar: IETF.RFC.`3986`.URI,
            gravatar: String,
            url: IETF.RFC.`3986`.URI,
            html: IETF.RFC.`3986`.URI,
            type: String,
            isSiteAdmin: Bool
        ) {
            self.id = id
            self.login = login
            self.node = node
            self.avatar = avatar
            self.gravatar = gravatar
            self.url = url
            self.html = html
            self.type = type
            self.isSiteAdmin = isSiteAdmin
        }
    }
}
