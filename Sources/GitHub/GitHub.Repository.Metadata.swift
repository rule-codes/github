public import IETF_RFC_3339
public import IETF_RFC_3986

extension GitHub.Repository {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct Metadata: Equatable, Hashable, Sendable {
        public let id: ID
        public let node: String
        public let name: Name
        public let slug: Slug
        public let owner: GitHub.Owner.Summary
        public let html: IETF.RFC.`3986`.URI
        public let url: IETF.RFC.`3986`.URI
        public let homepage: IETF.RFC.`3986`.URI?
        public let description: String?
        public let isPrivate: Bool
        public let isFork: Bool
        public let isArchived: Bool
        public let isDisabled: Bool
        public let isTemplate: Bool
        public let hasIssues: Bool
        public let hasProjects: Bool
        public let hasDownloads: Bool
        public let hasWiki: Bool
        public let hasPages: Bool
        public let isForkable: Bool
        // swift-linter:disable:next raw concept
        // REASON: GitHub's language is a programming-language name such as Swift, not a human language, so IETF.RFC.`5646`.Tag is wrong and no type here owns it
        public let language: String?
        public let visibility: Visibility
        public let branch: String
        public let topics: [String]
        public let license: License?
        public let stargazers: UInt64
        public let forks: UInt64
        public let issues: UInt64
        public let watchers: UInt64
        public let size: UInt64
        public let created: IETF.RFC.`3339`.DateTime
        public let updated: IETF.RFC.`3339`.DateTime
        public let pushed: IETF.RFC.`3339`.DateTime?
        public let security: Security?

        public init(
            id: ID,
            node: String,
            name: Name,
            slug: Slug,
            owner: GitHub.Owner.Summary,
            html: IETF.RFC.`3986`.URI,
            url: IETF.RFC.`3986`.URI,
            homepage: IETF.RFC.`3986`.URI?,
            description: String?,
            isPrivate: Bool,
            isFork: Bool,
            isArchived: Bool,
            isDisabled: Bool,
            isTemplate: Bool,
            hasIssues: Bool,
            hasProjects: Bool,
            hasDownloads: Bool,
            hasWiki: Bool,
            hasPages: Bool,
            isForkable: Bool,
            // swift-linter:disable:next raw concept
            // REASON: GitHub's language is a programming-language name such as Swift, not a human language, so IETF.RFC.`5646`.Tag is wrong and no type here owns it
            language: String?,
            visibility: Visibility,
            branch: String,
            topics: [String],
            license: License?,
            stargazers: UInt64,
            forks: UInt64,
            issues: UInt64,
            watchers: UInt64,
            size: UInt64,
            created: IETF.RFC.`3339`.DateTime,
            updated: IETF.RFC.`3339`.DateTime,
            pushed: IETF.RFC.`3339`.DateTime?,
            security: Security? = nil
        ) {
            self.id = id
            self.node = node
            self.name = name
            self.slug = slug
            self.owner = owner
            self.html = html
            self.url = url
            self.homepage = homepage
            self.description = description
            self.isPrivate = isPrivate
            self.isFork = isFork
            self.isArchived = isArchived
            self.isDisabled = isDisabled
            self.isTemplate = isTemplate
            self.hasIssues = hasIssues
            self.hasProjects = hasProjects
            self.hasDownloads = hasDownloads
            self.hasWiki = hasWiki
            self.hasPages = hasPages
            self.isForkable = isForkable
            self.language = language
            self.visibility = visibility
            self.branch = branch
            self.topics = topics
            self.license = license
            self.stargazers = stargazers
            self.forks = forks
            self.issues = issues
            self.watchers = watchers
            self.size = size
            self.created = created
            self.updated = updated
            self.pushed = pushed
            self.security = security
        }
    }
}
