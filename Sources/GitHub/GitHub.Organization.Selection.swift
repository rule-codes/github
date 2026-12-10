extension GitHub.Organization {
    @frozen public enum Selection: String, Equatable, Hashable, Sendable {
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
