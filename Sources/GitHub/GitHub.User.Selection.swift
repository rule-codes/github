extension GitHub.User {
    @frozen public enum Selection: String, Equatable, Hashable, Sendable {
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
