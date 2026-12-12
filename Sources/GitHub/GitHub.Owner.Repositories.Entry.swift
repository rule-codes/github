extension GitHub.Owner.Repositories {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Entry: Equatable, Hashable, Sendable {
        public let name: GitHub.Repository.Name
        public let visibility: GitHub.Repository.Visibility
        public let archived: Bool
        public let empty: Bool
        public let description: String?

        public init(
            name: GitHub.Repository.Name,
            visibility: GitHub.Repository.Visibility,
            archived: Bool,
            empty: Bool = false,
            description: String?
        ) {
            self.name = name
            self.visibility = visibility
            self.archived = archived
            self.empty = empty
            self.description = description
        }
    }
}
