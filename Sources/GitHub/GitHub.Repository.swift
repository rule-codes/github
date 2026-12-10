public import Tagged

extension GitHub {
    @frozen public enum Repository: Sendable {}
}

extension GitHub.Repository {
    public typealias ID = Tagged<GitHub.Repository, UInt64>

    public typealias Name = Tagged<GitHub.Repository, String>
}
