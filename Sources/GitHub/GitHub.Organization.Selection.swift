extension GitHub.Organization {
    /// Which of an organization's repositories a listing holds: GitHub's `type` parameter of `/orgs/{org}/repos`.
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
