extension GitHub.Repository {
    // UNFROZEN: a GitHub API request; more of its parameters may be sent.
    public struct Content: Equatable, Hashable, Sendable {
        public let organization: GitHub.Organization.Name
        public let repository: GitHub.Repository.Name
        public let path: GitHub.Repository.Path

        public init(
            organization: GitHub.Organization.Name,
            repository: GitHub.Repository.Name,
            path: GitHub.Repository.Path
        ) {
            self.organization = organization
            self.repository = repository
            self.path = path
        }
    }
}
