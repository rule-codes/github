public import JSON
import Tagged

extension GitHub.Owner.Repositories.Page: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        guard let kind = value.kind else { return .object([("data", .object([("repositoryOwner", .null)]))]) }
        let nodes = value.entries.map { entry in
            JSON.object([
                ("name", .string(entry.name.underlying)),
                ("visibility", .string(entry.visibility.rawValue.uppercased())),
                ("isArchived", .bool(entry.archived)),
                ("isEmpty", .bool(entry.empty)),
                ("description", GitHub.Reading.string(entry.description)),
            ])
        }
        let repositories = JSON.object([
            ("totalCount", .number(value.total)),
            ("pageInfo", .object([("hasNextPage", .bool(value.next != nil)), ("endCursor", GitHub.Reading.string(value.next))])),
            ("nodes", .array(nodes)),
        ])
        return .object([("data", .object([("repositoryOwner", .object([("__typename", .string(kind.rawValue)), ("repositories", repositories)]))]))])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        if let errors = json["errors"].array, !errors.isEmpty { throw .typeMismatch(expected: "data", got: "errors") }
        let owner = json["data"]["repositoryOwner"]
        guard json["data"].isObject else { throw .typeMismatch(expected: "data", got: GitHub.Reading.kind(json["data"])) }
        if owner.isNull { return Self(kind: nil, total: 0, entries: [], next: nil) }
        let typename = try GitHub.Reading.text(owner["__typename"])
        guard let kind = GitHub.Owner.Kind(rawValue: typename) else { throw .typeMismatch(expected: "Organization or User", got: typename) }
        let repositories = owner["repositories"]
        var entries: [GitHub.Owner.Repositories.Entry] = []
        for node in try GitHub.Reading.array(repositories["nodes"]) {
            let visibility = try GitHub.Reading.text(node["visibility"])
            guard let level = GitHub.Repository.Visibility(rawValue: visibility.lowercased()) else {
                throw .typeMismatch(expected: "visibility", got: visibility)
            }
            let name = try GitHub.Reading.text(node["name"])
            guard !name.isEmpty else { throw .typeMismatch(expected: "repository name", got: name) }
            let description = node["description"].isString && !String(node["description"]).isEmpty ? String(node["description"]) : nil
            entries.append(
                .init(
                    name: .init(name),
                    visibility: level,
                    archived: try GitHub.Reading.flag(node["isArchived"]),
                    empty: try GitHub.Reading.flag(node["isEmpty"]),
                    description: description
                )
            )
        }
        let more = try GitHub.Reading.flag(repositories["pageInfo"]["hasNextPage"])
        return Self(
            kind: kind,
            total: try GitHub.Reading.integer(repositories["totalCount"]),
            entries: entries,
            next: more ? try GitHub.Reading.text(repositories["pageInfo"]["endCursor"]) : nil
        )
    }
}

extension GitHub.Owner.Repositories.Page: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
