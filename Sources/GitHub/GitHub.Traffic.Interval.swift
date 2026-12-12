extension GitHub.Traffic {
    // UNFROZEN: GitHub may add values to this list.
    public enum Interval: String, Equatable, Hashable, Sendable {
        case day
        case week
    }
}

extension GitHub.Traffic.Interval: LosslessStringConvertible {
    public init?(_ description: String) {
        self.init(rawValue: description)
    }
}

extension GitHub.Traffic.Interval: CustomStringConvertible {
    public var description: String { rawValue }
}
