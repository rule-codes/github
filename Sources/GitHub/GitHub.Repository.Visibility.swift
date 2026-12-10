extension GitHub.Repository {
    @frozen public enum Visibility: String, Equatable, Hashable, Sendable {
        case `public`
        case `private`
        case `internal`
    }
}

extension GitHub.Repository.Visibility: CustomStringConvertible {
    public var description: String { self.rawValue }
}
