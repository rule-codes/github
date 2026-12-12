extension GitHub.User {
    // UNFROZEN: GitHub may add values to this list.
    public enum Selection: String, Equatable, Hashable, Sendable {
        case all
        case owner
        case `public`
        case `private`
        case member
    }
}

extension GitHub.User.Selection: CustomStringConvertible {
    public var description: String { self.rawValue }
}

extension GitHub.User.Selection: LosslessStringConvertible {
    public init?(_ description: String) {
        self.init(rawValue: description)
    }
}
