extension GitHub.Issue {
    @frozen public enum State: String, Equatable, Hashable, Sendable {
        case open
        case closed
    }
}
