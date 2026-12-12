extension GitHub {
    public protocol Paged: Hashable, Sendable {
        func page(_ number: GitHub.Page.Number, size: GitHub.Page.Size?) -> Self
    }
}
