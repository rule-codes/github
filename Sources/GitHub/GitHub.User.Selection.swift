extension GitHub.User {
    /// Which of the authenticated user's repositories a listing holds: GitHub's `type` parameter of `/user/repos`.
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
