public import Tagged

extension GitHub {
    public enum Branch {}
}

extension GitHub.Branch {
    public typealias Name = Tagged<GitHub.Branch, String>
}
