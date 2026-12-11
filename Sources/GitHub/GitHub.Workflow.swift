public import Tagged

extension GitHub {
    public enum Workflow: Sendable {}
}

extension GitHub.Workflow {
    public typealias ID = Tagged<GitHub.Workflow, UInt64>
}
