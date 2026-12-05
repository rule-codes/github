public import IETF_RFC_3339

extension GitHub.Repository {
    /// A user who starred a repository, and when.
    public struct Stargazer: Equatable, Hashable, Sendable {
        public let user: GitHub.User.Summary
        public let starred: IETF.RFC.`3339`.DateTime

        public init(
            user: GitHub.User.Summary,
            starred: IETF.RFC.`3339`.DateTime
        ) {
            self.user = user
            self.starred = starred
        }
    }
}
