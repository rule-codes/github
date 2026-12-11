public import IETF_RFC_3339
public import Tagged

extension GitHub.Issue.Comments {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Entry: Equatable, Hashable, Sendable {
        public let id: ID
        public let body: String
        public let author: GitHub.User.Login
        public let association: String
        public let app: String?
        public let created: IETF.RFC.`3339`.DateTime
        public let address: String

        public init(
            id: ID,
            body: String,
            author: GitHub.User.Login,
            association: String,
            app: String?,
            created: IETF.RFC.`3339`.DateTime,
            address: String
        ) {
            self.id = id
            self.body = body
            self.author = author
            self.association = association
            self.app = app
            self.created = created
            self.address = address
        }
    }
}

extension GitHub.Issue.Comments.Entry {
    public typealias ID = Tagged<GitHub.Issue.Comments.Entry, Int64>
}
