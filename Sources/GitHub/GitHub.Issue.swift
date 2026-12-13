public import Tagged

extension GitHub {
    public enum Issue {}
}

extension GitHub.Issue {
    public typealias Number = Tagged<GitHub.Issue, Int>
}
