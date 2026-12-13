public import Tagged

extension GitHub.Workflow {
    @frozen public enum Identifier: Equatable, Hashable, Sendable {
        case id(GitHub.Workflow.ID)
        case file(String)
    }
}

extension GitHub.Workflow.Identifier: CustomStringConvertible {
    public var description: String {
        switch self {
        case .id(let id): "\(id.underlying)"
        case .file(let name): name
        }
    }
}

extension GitHub.Workflow.Identifier: LosslessStringConvertible {
    public init?(_ description: String) {
        guard !description.isEmpty, description != ".", description != ".." else { return nil }
        self =
            if let id = UInt64(description) {
                .id(.init(id))
            } else {
                .file(description)
            }
    }
}
