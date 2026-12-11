public import Email
public import IETF_RFC_3339
public import IETF_RFC_3986

extension GitHub.User {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Profile: Equatable, Hashable, Sendable {
        public let id: GitHub.User.ID
        public let login: GitHub.User.Login
        public let name: String?
        public let email: Email::Email.Address?
        public let avatar: IETF.RFC.`3986`.URI
        public let bio: String?
        public let company: String?
        public let blog: String?
        public let location: String?
        public let repositories: UInt64
        public let gists: UInt64
        public let followers: UInt64
        public let following: UInt64
        public let created: IETF.RFC.`3339`.DateTime
        public let updated: IETF.RFC.`3339`.DateTime

        public init(
            id: GitHub.User.ID,
            login: GitHub.User.Login,
            name: String?,
            email: Email::Email.Address?,
            avatar: IETF.RFC.`3986`.URI,
            bio: String?,
            company: String?,
            blog: String?,
            location: String?,
            repositories: UInt64,
            gists: UInt64,
            followers: UInt64,
            following: UInt64,
            created: IETF.RFC.`3339`.DateTime,
            updated: IETF.RFC.`3339`.DateTime
        ) {
            self.id = id
            self.login = login
            self.name = name
            self.email = email
            self.avatar = avatar
            self.bio = bio
            self.company = company
            self.blog = blog
            self.location = location
            self.repositories = repositories
            self.gists = gists
            self.followers = followers
            self.following = following
            self.created = created
            self.updated = updated
        }
    }
}
