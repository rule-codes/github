extension GitHub.Organization {
    // UNFROZEN: a GitHub API request; more of its parameters may be sent.
    public struct Repositories: Equatable, Hashable, Sendable {
        public let organization: GitHub.Organization.Name
        public let type: GitHub.Organization.Selection
        public let page: GitHub.Page.Number
        public let size: GitHub.Page.Size

        public init(
            organization: GitHub.Organization.Name,
            type: GitHub.Organization.Selection,
            page: GitHub.Page.Number,
            size: GitHub.Page.Size
        ) {
            self.organization = organization
            self.type = type
            self.page = page
            self.size = size
        }
    }
}
