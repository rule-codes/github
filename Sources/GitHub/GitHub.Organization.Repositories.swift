extension GitHub.Organization {
    /// A request for one page of an organization's repositories: `GET /orgs/{org}/repos`.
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
