extension GitHub.Owner {
    @frozen public enum Kind: String, Equatable, Hashable, Sendable {
        case organization = "Organization"
        case user = "User"
    }
}
