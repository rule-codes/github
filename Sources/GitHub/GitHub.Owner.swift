public import Tagged

extension GitHub {
    public enum Owner: Sendable {}
}

extension GitHub.Owner {
    public typealias ID = Tagged<GitHub.Owner, UInt64>

    public typealias Login = Tagged<GitHub.Owner, String>
}
