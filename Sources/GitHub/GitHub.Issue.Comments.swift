public import IETF_RFC_3339

extension GitHub.Issue {
    /// The request for the comments of one issue, oldest first: those changed at or after `since`, or all of them.
    public struct Comments: Equatable, Hashable, Sendable {
        public let repository: GitHub.Repository.Slug
        public let number: Int
        public let since: IETF.RFC.`3339`.DateTime?

        public init(repository: GitHub.Repository.Slug, number: Int, since: IETF.RFC.`3339`.DateTime? = nil) {
            self.repository = repository
            self.number = number
            self.since = since
        }
    }
}

extension GitHub.Issue.Comments {
    /// One comment on an issue: who wrote it, how GitHub relates them to the repository, and the GitHub App it was
    /// written through, if any.
    public struct Entry: Equatable, Hashable, Sendable {
        public let id: Int64
        public let body: String
        /// The login of the account the comment is shown under.
        public let author: String
        /// GitHub's `author_association`, such as OWNER, MEMBER, COLLABORATOR or NONE.
        public let association: String
        /// The slug of the GitHub App the comment was written through; nil when it was written directly.
        public let app: String?
        public let created: IETF.RFC.`3339`.DateTime
        public let address: String

        public init(
            id: Int64,
            body: String,
            author: String,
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
