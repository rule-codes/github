extension GitHub.Traversal {
    @frozen public enum Duplicate: Equatable, Hashable, Sendable {
        case preserve
        case first
        case last
        case reject
    }
}
