public import Tagged

extension GitHub {
    @frozen public enum User: Sendable {}
}

extension GitHub.User {
    public typealias ID = Tagged<GitHub.User, UInt64>

    public typealias Login = Tagged<GitHub.User, String>
}
