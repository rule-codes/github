extension GitHub {
    /// The direction a listing is sorted in.
    public enum Direction: String, Equatable, Hashable, Sendable {
        case ascending = "asc"
        case descending = "desc"
    }
}

extension GitHub.Direction: CustomStringConvertible {
    public var description: String { self.rawValue }
}
