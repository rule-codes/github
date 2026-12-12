public import JSON
import Tagged

extension GitHub.Owner.Repositories {
    static let query = """
        query($owner: String!, $after: String, $first: Int!, $privacy: RepositoryPrivacy) { repositoryOwner(login: $owner) { __typename \
        ... on Organization { repositories(first: $first, after: $after, privacy: $privacy) { ...page } } \
        ... on User { repositories(first: $first, after: $after, privacy: $privacy, ownerAffiliations: OWNER) { ...page } } } } \
        fragment page on RepositoryConnection { totalCount pageInfo { hasNextPage endCursor } nodes { name visibility isArchived isEmpty description } }
        """
}

extension GitHub.Owner.Repositories: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("query", .string(Self.query)),
            (
                "variables",
                .object([
                    ("owner", .string(value.owner.underlying)),
                    ("after", GitHub.Reading.string(value.after)),
                    ("first", .number(value.size.count)),
                    ("privacy", value.public ? .string("PUBLIC") : .null),
                ])
            ),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        let query = try GitHub.Reading.text(json["query"])
        guard query == Self.query else { throw .typeMismatch(expected: "the query of an owner's repositories", got: "another query") }
        let variables = json["variables"]
        let first = try GitHub.Reading.integer(variables["first"])
        guard first > 0, let size = GitHub.Page.Size(rawValue: UInt(first)) else { throw .typeMismatch(expected: "page size", got: "\(first)") }
        let privacy = try GitHub.Reading.optional(variables["privacy"])
        guard privacy == nil || privacy == "PUBLIC" else { throw .typeMismatch(expected: "PUBLIC or null", got: privacy ?? "") }
        return Self(
            owner: .init(try GitHub.Reading.text(variables["owner"])),
            public: privacy != nil,
            after: try GitHub.Reading.optional(variables["after"]),
            size: size
        )
    }
}

extension GitHub.Owner.Repositories: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
