extension GitHub.Traffic {
    /// The span each sample counts.
    public enum Interval: String, Equatable, Hashable, Sendable {
        case day
        case week
    }
}
