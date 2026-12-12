extension GitHub.Organization {
    // UNFROZEN: GitHub may add values to this list.
    public enum Selection: String, Equatable, Hashable, Sendable {
        case all
        case `public`
        case `private`
        case forks
        case sources
        case member
    }
}

extension GitHub.Organization.Selection: CustomStringConvertible {
    public var description: String { self.rawValue }
}

extension GitHub.Organization.Selection: LosslessStringConvertible {
    public init?(_ description: String) {
        self.init(rawValue: description)
    }
}
