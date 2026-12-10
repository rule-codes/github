extension GitHub.Repository {
    @frozen public enum Sort: String, Equatable, Hashable, Sendable {
        case created
        case updated
        case pushed
        case fullName = "full_name"
    }
}

extension GitHub.Repository.Sort: CustomStringConvertible {
    public var description: String { self.rawValue }
}
