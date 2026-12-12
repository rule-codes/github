public import IETF_RFC_3339
public import Tagged

extension GitHub.Issue {
    public typealias Number = Tagged<GitHub.Issue, Int>

    // UNFROZEN: a GitHub API request; more of its parameters may be sent.
    public struct Comments: Equatable, Hashable, Sendable {
        public let repository: GitHub.Repository.Slug
        public let number: Number
        public let since: IETF.RFC.`3339`.DateTime?
        public let page: GitHub.Page.Number
        public let size: GitHub.Page.Size

        public init(
            repository: GitHub.Repository.Slug,
            number: Number,
            since: IETF.RFC.`3339`.DateTime? = nil,
            page: GitHub.Page.Number = .first,
            size: GitHub.Page.Size = .maximum
        ) {
            self.repository = repository
            self.number = number
            self.since = since
            self.page = page
            self.size = size
        }
    }
}
