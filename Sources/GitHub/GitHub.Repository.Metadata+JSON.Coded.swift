import IETF_RFC_3339
import IETF_RFC_3986
public import JSON
import Tagged

extension GitHub.Repository.Metadata: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("id", .number(value.id.underlying)),
            ("node_id", .string(value.node)),
            ("name", .string(value.name.underlying)),
            ("full_name", .string(value.slug.description)),
            ("owner", GitHub.Owner.Summary.serialize(value.owner)),
            ("html_url", .string("\(value.html)")),
            ("url", .string("\(value.url)")),
            ("homepage", value.homepage.map { JSON.string("\($0)") } ?? .null),
            ("description", GitHub.Reading.string(value.description)),
            ("private", .bool(value.isPrivate)),
            ("fork", .bool(value.isFork)),
            ("archived", .bool(value.isArchived)),
            ("disabled", .bool(value.isDisabled)),
            ("is_template", .bool(value.isTemplate)),
            ("has_issues", .bool(value.hasIssues)),
            ("has_projects", .bool(value.hasProjects)),
            ("has_downloads", .bool(value.hasDownloads)),
            ("has_wiki", .bool(value.hasWiki)),
            ("has_pages", .bool(value.hasPages)),
            ("allow_forking", .bool(value.isForkable)),
            ("language", GitHub.Reading.string(value.language)),
            ("visibility", .string(value.visibility.rawValue)),
            ("default_branch", .string(value.branch)),
            ("topics", .array(value.topics.map { JSON.string($0) })),
            ("license", value.license.map { GitHub.Repository.License.serialize($0) } ?? .null),
            ("stargazers_count", .number(value.stargazers)),
            ("forks_count", .number(value.forks)),
            ("open_issues_count", .number(value.issues)),
            ("watchers_count", .number(value.watchers)),
            ("size", .number(value.size)),
            ("created_at", .string("\(value.created)")),
            ("updated_at", .string("\(value.updated)")),
            ("pushed_at", value.pushed.map { JSON.string("\($0)") } ?? .null),
            ("security_and_analysis", value.security.map { GitHub.Repository.Security.serialize($0) } ?? .null),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        let visibility = try GitHub.Reading.text(json["visibility"])
        guard let kind = GitHub.Repository.Visibility(rawValue: visibility) else {
            throw .typeMismatch(expected: "visibility", got: visibility)
        }
        let full = try GitHub.Reading.text(json["full_name"])
        guard let slug = GitHub.Repository.Slug(full) else { throw .typeMismatch(expected: "owner/name", got: full) }
        var topics: [String] = []
        for topic in try GitHub.Reading.array(json["topics"]) {
            topics.append(try GitHub.Reading.text(topic))
        }
        let homepage = try GitHub.Reading.optional(json["homepage"])
        return Self(
            id: .init(try GitHub.Reading.count(json["id"])),
            node: try GitHub.Reading.text(json["node_id"]),
            name: .init(try GitHub.Reading.text(json["name"])),
            slug: slug,
            owner: try GitHub.Owner.Summary.deserialize(json["owner"]),
            html: try GitHub.Reading.uri(json["html_url"]),
            url: try GitHub.Reading.uri(json["url"]),
            homepage: (homepage?.isEmpty ?? true) ? nil : try GitHub.Reading.uri(json["homepage"]),
            description: try GitHub.Reading.optional(json["description"]),
            isPrivate: try GitHub.Reading.flag(json["private"]),
            isFork: try GitHub.Reading.flag(json["fork"]),
            isArchived: try GitHub.Reading.flag(json["archived"]),
            isDisabled: try GitHub.Reading.flag(json["disabled"]),
            isTemplate: try GitHub.Reading.flag(json["is_template"]),
            hasIssues: try GitHub.Reading.flag(json["has_issues"]),
            hasProjects: try GitHub.Reading.flag(json["has_projects"]),
            hasDownloads: try GitHub.Reading.flag(json["has_downloads"]),
            hasWiki: try GitHub.Reading.flag(json["has_wiki"]),
            hasPages: try GitHub.Reading.flag(json["has_pages"]),
            isForkable: try GitHub.Reading.flag(json["allow_forking"]),
            language: try GitHub.Reading.optional(json["language"]),
            visibility: kind,
            branch: try GitHub.Reading.text(json["default_branch"]),
            topics: topics,
            license: json["license"].isNull ? nil : try GitHub.Repository.License.deserialize(json["license"]),
            stargazers: try GitHub.Reading.count(json["stargazers_count"]),
            forks: try GitHub.Reading.count(json["forks_count"]),
            issues: try GitHub.Reading.count(json["open_issues_count"]),
            watchers: try GitHub.Reading.count(json["watchers_count"]),
            size: try GitHub.Reading.count(json["size"]),
            created: try GitHub.Reading.time(json["created_at"]),
            updated: try GitHub.Reading.time(json["updated_at"]),
            pushed: json["pushed_at"].isNull ? nil : try GitHub.Reading.time(json["pushed_at"]),
            security: json["security_and_analysis"]["secret_scanning"].isObject
                ? try GitHub.Repository.Security.deserialize(json["security_and_analysis"]) : nil
        )
    }
}

extension GitHub.Repository.Metadata: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}

extension GitHub.Repository.Metadata: GitHub.Listed {}
