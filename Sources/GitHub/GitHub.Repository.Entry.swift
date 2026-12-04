extension GitHub.Repository {
    /// What a path in a repository names.
    public enum Entry: String, Equatable, Hashable, Sendable {
        case directory = "dir"
        case file
        case submodule
        case symbolicLink = "symlink"
    }
}
