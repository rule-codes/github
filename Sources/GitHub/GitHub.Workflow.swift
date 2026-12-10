public import Tagged

extension GitHub {
    @frozen public enum Workflow: Sendable {}
}

extension GitHub.Workflow {
    public typealias ID = Tagged<GitHub.Workflow, UInt64>
}
