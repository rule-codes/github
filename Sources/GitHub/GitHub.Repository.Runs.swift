extension GitHub.Repository {
    // UNFROZEN: a GitHub API request; more of its parameters may be sent.
    public struct Runs: Equatable, Hashable, Sendable {
        public let repository: GitHub.Repository.Slug
        public let branch: String
        public let page: GitHub.Page.Number
        public let size: GitHub.Page.Size

        public init(
            repository: GitHub.Repository.Slug,
            branch: String,
            page: GitHub.Page.Number = .first,
            size: GitHub.Page.Size = .maximum
        ) {
            self.repository = repository
            self.branch = branch
            self.page = page
            self.size = size
        }
    }
}
