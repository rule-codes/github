extension GitHub.Repository {
    // UNFROZEN: GitHub may add values to this list.
    public enum Sort: String, Equatable, Hashable, Sendable {
        case created
        case updated
        case pushed
        case fullName = "full_name"
    }
}

extension GitHub.Repository.Sort: CustomStringConvertible {
    public var description: String { self.rawValue }
}

extension GitHub.Repository.Sort: LosslessStringConvertible {
    public init?(_ description: String) {
        self.init(rawValue: description)
    }
}
