extension GitHub.Owner {
    // UNFROZEN: a GitHub API request; more of its parameters may be sent.
    public struct Repositories: Equatable, Hashable, Sendable {
        public let owner: GitHub.Owner.Login
        public let `public`: Bool
        public let after: String?
        public let size: GitHub.Page.Size

        public init(owner: GitHub.Owner.Login, public: Bool = false, after: String? = nil, size: GitHub.Page.Size = .maximum) {
            self.owner = owner
            self.public = `public`
            self.after = after
            self.size = size
        }
    }
}

extension GitHub.Owner.Repositories {
    public func next(after page: GitHub.Owner.Repositories.Page) -> Self? {
        page.next.map { Self(owner: owner, public: `public`, after: $0, size: size) }
    }
}
