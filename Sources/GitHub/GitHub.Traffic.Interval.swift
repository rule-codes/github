extension GitHub.Traffic {
    @frozen public enum Interval: String, Equatable, Hashable, Sendable {
        case day
        case week
    }
}
