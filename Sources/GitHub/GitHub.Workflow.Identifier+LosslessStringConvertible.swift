import Tagged

extension GitHub.Workflow.Identifier: LosslessStringConvertible {
    public init?(_ description: String) {
        guard !description.isEmpty, description != ".", description != ".." else { return nil }
        if let id = UInt64(description) {
            self = .id(.init(id))
        } else {
            self = .file(description)
        }
    }
}
