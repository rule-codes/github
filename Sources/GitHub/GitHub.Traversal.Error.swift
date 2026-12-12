extension GitHub.Traversal {
    // UNFROZEN: errors gain cases as the client grows.
    public enum Error: Swift.Error, Sendable, Equatable {
        case cycle
        case duplicate(GitHub.Repository.ID)
        case items
        case page(GitHub.Page.Error)
        case pages
        case repeated(String)
    }
}
