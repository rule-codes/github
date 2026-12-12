import IETF_RFC_3339
import IETF_RFC_3986
public import JSON
import Tagged

extension GitHub.Repository.Metadata {
    public struct Coder: JSON.Coding, Sendable {
        let object = JSON.Object(
            JSON.Member("id", GitHub.Reading.Count()),
            JSON.Member("node_id", JSON.String()),
            JSON.Member("name", JSON.String()),
            JSON.Member("full_name", JSON.String()),
            JSON.Member("owner", GitHub.Owner.Summary.coder),
            JSON.Member("html_url", JSON.String()),
            JSON.Member("url", JSON.String()),
            JSON.Member("homepage", JSON.Optional(JSON.String()), absent: .some(nil)),
            JSON.Member("description", JSON.Optional(JSON.String()), absent: .some(nil)),
            JSON.Member("private", JSON.Bool()),
            JSON.Member("fork", JSON.Bool()),
            JSON.Member("archived", JSON.Bool()),
            JSON.Member("disabled", JSON.Bool()),
            JSON.Member("is_template", JSON.Bool()),
            JSON.Member("has_issues", JSON.Bool()),
            JSON.Member("has_projects", JSON.Bool()),
            JSON.Member("has_downloads", JSON.Bool()),
            JSON.Member("has_wiki", JSON.Bool()),
            JSON.Member("has_pages", JSON.Bool()),
            JSON.Member("allow_forking", JSON.Bool()),
            JSON.Member("language", JSON.Optional(JSON.String()), absent: .some(nil)),
            JSON.Member("visibility", JSON.String()),
            JSON.Member("default_branch", JSON.String()),
            JSON.Member("topics", JSON.Array(JSON.String())),
            JSON.Member("license", JSON.Optional(GitHub.Repository.License.coder), absent: .some(nil)),
            JSON.Member("stargazers_count", GitHub.Reading.Count()),
            JSON.Member("forks_count", GitHub.Reading.Count()),
            JSON.Member("open_issues_count", GitHub.Reading.Count()),
            JSON.Member("watchers_count", GitHub.Reading.Count()),
            JSON.Member("size", GitHub.Reading.Count()),
            JSON.Member("created_at", JSON.String()),
            JSON.Member("updated_at", JSON.String()),
            JSON.Member("pushed_at", JSON.Optional(JSON.String()), absent: .some(nil)),
            JSON.Member(
                "security_and_analysis",
                JSON.Optional(JSON.Object(JSON.Member("secret_scanning", JSON.Optional(JSON.Object(JSON.Member("status", JSON.String()))), absent: .some(nil)))),
                absent: .some(nil)
            )
        )

        public init() {}

        public var shape: JSON.Shape { object.shape }

        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> GitHub.Repository.Metadata {
            let output = try object.parse(&input)
            guard let visibility = GitHub.Repository.Visibility(rawValue: output.21) else {
                throw .typeMismatch(expected: "visibility", got: output.21)
            }
            guard let slug = GitHub.Repository.Slug(output.3) else { throw .typeMismatch(expected: "owner/name", got: output.3) }
            let homepage = output.7.flatMap { $0.isEmpty ? nil : $0 }
            return GitHub.Repository.Metadata(
                id: .init(output.0),
                node: output.1,
                name: .init(output.2),
                slug: slug,
                owner: output.4,
                html: try GitHub.Reading.uri(output.5),
                url: try GitHub.Reading.uri(output.6),
                homepage: try GitHub.Reading.uri(homepage),
                description: output.8,
                isPrivate: output.9,
                isFork: output.10,
                isArchived: output.11,
                isDisabled: output.12,
                isTemplate: output.13,
                hasIssues: output.14,
                hasProjects: output.15,
                hasDownloads: output.16,
                hasWiki: output.17,
                hasPages: output.18,
                isForkable: output.19,
                language: output.20,
                visibility: visibility,
                branch: output.22,
                topics: output.23,
                license: output.24,
                stargazers: output.25,
                forks: output.26,
                issues: output.27,
                watchers: output.28,
                size: output.29,
                created: try GitHub.Reading.time(output.30),
                updated: try GitHub.Reading.time(output.31),
                pushed: try output.32.map(GitHub.Reading.time),
                security: output.33.flatMap { $0 }.map { GitHub.Repository.Security(isScanning: $0 == "enabled") }
            )
        }

        public func serialize(_ output: borrowing GitHub.Repository.Metadata, into buffer: inout [UInt8]) throws(JSON.Error) {
            try object.serialize(
                (
                    output.id.underlying,
                    output.node,
                    output.name.underlying,
                    output.slug.description,
                    output.owner,
                    GitHub.Reading.text(output.html),
                    GitHub.Reading.text(output.url),
                    output.homepage.map(GitHub.Reading.text),
                    output.description,
                    output.isPrivate,
                    output.isFork,
                    output.isArchived,
                    output.isDisabled,
                    output.isTemplate,
                    output.hasIssues,
                    output.hasProjects,
                    output.hasDownloads,
                    output.hasWiki,
                    output.hasPages,
                    output.isForkable,
                    output.language,
                    output.visibility.rawValue,
                    output.branch,
                    output.topics,
                    output.license,
                    output.stargazers,
                    output.forks,
                    output.issues,
                    output.watchers,
                    output.size,
                    GitHub.Reading.text(output.created),
                    GitHub.Reading.text(output.updated),
                    output.pushed.map(GitHub.Reading.text),
                    output.security.map { .some($0.isScanning ? "enabled" : "disabled") }
                ),
                into: &buffer
            )
        }
    }
}

extension GitHub.Repository.Metadata: JSON.Coded {
    public static var coder: Coder { Coder() }
}

extension GitHub.Repository.Metadata: GitHub.Listed {}
