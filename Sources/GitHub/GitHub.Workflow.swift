public import Tagged

extension GitHub {
    /// A GitHub Actions workflow of a repository.
    public enum Workflow: Sendable {}
}

extension GitHub.Workflow {
    public typealias ID = Tagged<GitHub.Workflow, UInt64>
}
