extension GitHub.Repository {
    @frozen public enum Entry: String, Equatable, Hashable, Sendable {
        case directory = "dir"
        case file
        case submodule
        case symbolicLink = "symlink"
    }
}
