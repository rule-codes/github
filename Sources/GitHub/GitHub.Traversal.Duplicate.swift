extension GitHub.Traversal {
    // UNFROZEN: the ways to treat a duplicate may grow.
    public enum Duplicate: Equatable, Hashable, Sendable {
        case preserve
        case first
        case last
        case rejected
    }
}
