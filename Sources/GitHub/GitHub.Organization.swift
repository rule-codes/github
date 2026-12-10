public import Tagged

extension GitHub {
    @frozen public enum Organization: Sendable {}
}

extension GitHub.Organization {
    public typealias Name = Tagged<GitHub.Organization, String>
}
