extension GitHub.Traffic {
    // UNFROZEN: a client that gains operations.
    public struct Client<Failure: Swift.Error>: Sendable {
        public var views: @Sendable (GitHub.Repository.Slug, GitHub.Traffic.Interval?) async throws(Failure) -> GitHub.Traffic.Views
        public var clones: @Sendable (GitHub.Repository.Slug, GitHub.Traffic.Interval?) async throws(Failure) -> GitHub.Traffic.Clones
        public var paths: @Sendable (GitHub.Repository.Slug) async throws(Failure) -> [GitHub.Traffic.Path]
        public var referrers: @Sendable (GitHub.Repository.Slug) async throws(Failure) -> [GitHub.Traffic.Referrer]

        public init(
            views:
                @escaping @Sendable (GitHub.Repository.Slug, GitHub.Traffic.Interval?) async throws(Failure) ->
                GitHub.Traffic.Views,
            clones:
                @escaping @Sendable (GitHub.Repository.Slug, GitHub.Traffic.Interval?) async throws(Failure) ->
                GitHub.Traffic.Clones,
            paths: @escaping @Sendable (GitHub.Repository.Slug) async throws(Failure) -> [GitHub.Traffic.Path],
            referrers: @escaping @Sendable (GitHub.Repository.Slug) async throws(Failure) -> [GitHub.Traffic.Referrer]
        ) {
            self.views = views
            self.clones = clones
            self.paths = paths
            self.referrers = referrers
        }
    }
}
