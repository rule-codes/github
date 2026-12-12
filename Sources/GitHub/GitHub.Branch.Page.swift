extension GitHub.Branch {
    @frozen public struct Page: Hashable, Sendable {
        public let repository: GitHub.Repository.Slug
        public let page: GitHub.Page.Number
        public let size: GitHub.Page.Size

        public init(repository: GitHub.Repository.Slug, page: GitHub.Page.Number = .first, size: GitHub.Page.Size = .maximum) {
            self.repository = repository
            self.page = page
            self.size = size
        }
    }
}
