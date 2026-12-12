extension GitHub.Repository {
    // UNFROZEN: GitHub may add values to this list.
    public enum Visibility: String, Equatable, Hashable, Sendable {
        case `public`
        case `private`
        case `internal`
    }
}

extension GitHub.Repository.Visibility: CustomStringConvertible {
    public var description: String { self.rawValue }
}

extension GitHub.Repository.Visibility: LosslessStringConvertible {
    public init?(_ description: String) {
        self.init(rawValue: description)
    }
}
