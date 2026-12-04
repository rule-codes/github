extension GitHub.Traversal {
    public enum Error: Swift.Error, Sendable, Equatable {
        /// A page named a request that was already read.
        case cycle
        /// A repository came back twice while duplicates are rejected.
        case duplicate(GitHub.Repository.ID)
        /// The listing holds more elements than the limit allows.
        case items
        case page(GitHub.Page.Error)
        /// The listing has more pages than the limit allows.
        case pages
    }
}
