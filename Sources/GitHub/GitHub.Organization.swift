public import Tagged

extension GitHub {
    public enum Organization: Sendable {}
}

extension GitHub.Organization {
    public typealias Name = Tagged<GitHub.Organization, String>
}
