public import Tagged

extension GitHub.Repository.Workflow {
    /// How a REST path names a workflow: by its numeric ID, or by the name of its file in `.github/workflows`,
    /// such as `ci.yml`.
    public enum Identifier: Equatable, Hashable, Sendable {
        case id(GitHub.Repository.Workflow.ID)
        case file(String)
    }
}

extension GitHub.Repository.Workflow.Identifier: CustomStringConvertible {
    /// The path segment GitHub reads: the ID in decimal, or the file name as written.
    public var description: String {
        switch self {
        case .id(let id): "\(id.underlying)"
        case .file(let name): name
        }
    }
}
