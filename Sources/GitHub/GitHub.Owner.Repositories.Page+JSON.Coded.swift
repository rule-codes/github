public import JSON
import Tagged

extension GitHub.Owner.Repositories.Page {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member(
                "data",
                JSON.Optional(
                    JSON.Object(
                        JSON.Member(
                            "repositoryOwner",
                            JSON.Optional(
                                JSON.Object(
                                    JSON.Member("__typename", JSON.String()),
                                    JSON.Member(
                                        "repositories",
                                        JSON.Object(
                                            JSON.Member("totalCount", JSON.Number<Int>()),
                                            JSON.Member("pageInfo", JSON.Object(JSON.Member("hasNextPage", JSON.Bool()), JSON.Member("endCursor", GitHub.Reading.Text(), absent: .some(nil)))),
                                            JSON.Member(
                                                "nodes",
                                                JSON.Array(
                                                    JSON.Object(
                                                        JSON.Member("name", JSON.String()),
                                                        JSON.Member("visibility", JSON.String()),
                                                        JSON.Member("isArchived", JSON.Bool()),
                                                        JSON.Member("isEmpty", JSON.Bool()),
                                                        JSON.Member("description", GitHub.Reading.Text(), absent: .some(nil))
                                                    )
                                                )
                                            )
                                        )
                                    )
                                )
                            ),
                            absent: .some(nil)
                        )
                    )
                ),
                absent: .some(nil)
            ),
            JSON.Member("errors", JSON.Optional(GitHub.Reading.Present(), nulls: .omitted), absent: .some(nil))
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Owner.Repositories.Page {
            let output = try object.parse(&input)
            guard output.1 != true else { throw .typeMismatch(expected: "data", got: "errors") }
            guard let data = output.0 else { throw .typeMismatch(expected: "data", got: "null") }
            guard let owner = data else { return GitHub.Owner.Repositories.Page(kind: nil, total: 0, entries: [], next: nil) }
            guard let kind = GitHub.Owner.Kind(rawValue: owner.0) else { throw .typeMismatch(expected: "Organization or User", got: owner.0) }
            let repositories = owner.1
            var entries: [GitHub.Owner.Repositories.Entry] = []
            for node in repositories.2 {
                guard let visibility = GitHub.Repository.Visibility(rawValue: node.1.lowercased()) else {
                    throw .typeMismatch(expected: "visibility", got: node.1)
                }
                guard !node.0.isEmpty else { throw .typeMismatch(expected: "repository name", got: node.0) }
                let description = node.4.flatMap { $0.isEmpty ? nil : $0 }
                entries.append(.init(name: .init(node.0), visibility: visibility, archived: node.2, empty: node.3, description: description))
            }
            let next: String?
            if repositories.1.0 {
                guard let cursor = repositories.1.1 else { throw .typeMismatch(expected: "end cursor", got: "null") }
                next = cursor
            } else {
                next = nil
            }
            return GitHub.Owner.Repositories.Page(kind: kind, total: repositories.0, entries: entries, next: next)
        }

        public func serialize(_ output: borrowing GitHub.Owner.Repositories.Page, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                (
                    .some(
                        output.kind.map { kind in
                            (
                                kind.rawValue,
                                (
                                    output.total,
                                    (output.next != nil, output.next),
                                    output.entries.map { entry in
                                        (entry.name.underlying, entry.visibility.rawValue.uppercased(), entry.archived, entry.empty, entry.description)
                                    }
                                )
                            )
                        }
                    ),
                    nil
                ),
                into: &buffer
            )
        }
    }
}

extension GitHub.Owner.Repositories.Page: JSON.Coded {
    public static var coder: Coder { Coder() }
}
