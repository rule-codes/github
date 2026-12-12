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

extension GitHub.Owner.Repositories {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("query", JSON.String()),
            JSON.Member(
                "variables",
                JSON.Object(
                    JSON.Member("owner", JSON.String()),
                    JSON.Member("after", JSON.Optional(JSON.String()), absent: .some(nil)),
                    JSON.Member("first", JSON.Number<Int>()),
                    JSON.Member("privacy", JSON.Optional(JSON.String()), absent: .some(nil))
                )
            )
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Owner.Repositories {
            let output = try object.parse(&input)
            guard output.0 == GitHub.Owner.Repositories.query else {
                throw .typeMismatch(expected: "the query of an owner's repositories", got: "another query")
            }
            let variables = output.1
            guard variables.2 > 0, let size = GitHub.Page.Size(rawValue: UInt(variables.2)) else {
                throw .typeMismatch(expected: "page size", got: "\(variables.2)")
            }
            guard variables.3 == nil || variables.3 == "PUBLIC" else { throw .typeMismatch(expected: "PUBLIC or null", got: variables.3 ?? "") }
            return GitHub.Owner.Repositories(owner: .init(variables.0), public: variables.3 != nil, after: variables.1, size: size)
        }

        public func serialize(_ output: borrowing GitHub.Owner.Repositories, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                (
                    GitHub.Owner.Repositories.query,
                    (output.owner.underlying, output.after, output.size.count, output.public ? "PUBLIC" : nil)
                ),
                into: &buffer
            )
        }
    }
}

extension GitHub.Owner.Repositories: JSON.Coded {
    public static var coder: Coder { Coder() }
}
