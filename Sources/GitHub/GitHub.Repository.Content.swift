extension GitHub.Repository {
    /// A request for what a path in a repository names: `GET /repos/{owner}/{repo}/contents/{path}`.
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
