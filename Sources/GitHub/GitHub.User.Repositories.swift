public import IETF_RFC_3339

extension GitHub.User {
    /// A request for one page of the repositories the authenticated user can reach: `GET /user/repos`.
    ///
    /// A `nil` parameter is left out, and GitHub uses its default: every visibility, for example.
    public struct Repositories: Equatable, Hashable, Sendable {
        public let visibility: GitHub.Repository.Visibility?
        public let affiliation: String?
        public let type: GitHub.User.Selection?
        public let sort: GitHub.Repository.Sort?
        public let direction: GitHub.Direction?
        public let page: GitHub.Page.Number?
        public let size: GitHub.Page.Size?
        public let since: IETF.RFC.`3339`.DateTime?
        public let before: IETF.RFC.`3339`.DateTime?

        public init(
            visibility: GitHub.Repository.Visibility? = nil,
            affiliation: String? = nil,
            type: GitHub.User.Selection? = nil,
            sort: GitHub.Repository.Sort? = nil,
            direction: GitHub.Direction? = nil,
            page: GitHub.Page.Number? = nil,
            size: GitHub.Page.Size? = nil,
            since: IETF.RFC.`3339`.DateTime? = nil,
            before: IETF.RFC.`3339`.DateTime? = nil
        ) {
            self.visibility = visibility
            self.affiliation = affiliation
            self.type = type
            self.sort = sort
            self.direction = direction
            self.page = page
            self.size = size
            self.since = since
            self.before = before
        }
    }
}
