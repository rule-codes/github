public import Tagged

extension GitHub.Workflow {
    /// One run of a GitHub Actions workflow.
    public enum Run: Sendable {}
}

extension GitHub.Workflow.Run {
    public typealias ID = Tagged<GitHub.Workflow.Run, UInt64>
}
