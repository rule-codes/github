public import Tagged

extension GitHub.Workflow {
    public enum Run: Sendable {}
}

extension GitHub.Workflow.Run {
    public typealias ID = Tagged<GitHub.Workflow.Run, UInt64>
}
