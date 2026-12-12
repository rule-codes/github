public import JSON

extension GitHub.Project.AddItem {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("query", JSON.String(), absent: GitHub.Project.AddItem.mutation),
            JSON.Member("variables", JSON.Object(JSON.Member("projectId", JSON.String()), JSON.Member("contentId", JSON.String())))
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Project.AddItem {
            let output = try object.parse(&input)
            return GitHub.Project.AddItem(projectNodeID: output.1.0, contentNodeID: output.1.1)
        }

        public func serialize(_ output: borrowing GitHub.Project.AddItem, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                (GitHub.Project.AddItem.mutation, (output.projectNodeID, output.contentNodeID)),
                into: &buffer
            )
        }
    }
}

extension GitHub.Project.AddItem: JSON.Coded {
    public static var coder: Coder { Coder() }
}
