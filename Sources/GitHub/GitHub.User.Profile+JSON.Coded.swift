import Email
import IETF_RFC_3339
import IETF_RFC_3986
public import JSON
import Tagged

extension GitHub.User.Profile: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("login", .string(value.login.underlying)),
            ("id", .number(value.id.underlying)),
            ("name", GitHub.Reading.string(value.name)),
            ("email", value.email.map { JSON.string("\($0)") } ?? .null),
            ("avatar_url", .string("\(value.avatar)")),
            ("bio", GitHub.Reading.string(value.bio)),
            ("company", GitHub.Reading.string(value.company)),
            ("blog", GitHub.Reading.string(value.blog)),
            ("location", GitHub.Reading.string(value.location)),
            ("public_repos", .number(value.repositories)),
            ("public_gists", .number(value.gists)),
            ("followers", .number(value.followers)),
            ("following", .number(value.following)),
            ("created_at", .string("\(value.created)")),
            ("updated_at", .string("\(value.updated)")),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        let email = try GitHub.Reading.optional(json["email"])
        return Self(
            id: .init(try GitHub.Reading.count(json["id"])),
            login: .init(try GitHub.Reading.text(json["login"])),
            name: try GitHub.Reading.optional(json["name"]),
            email: (email?.isEmpty ?? true) ? nil : try GitHub.Reading.address(json["email"]),
            avatar: try GitHub.Reading.uri(json["avatar_url"]),
            bio: try GitHub.Reading.optional(json["bio"]),
            company: try GitHub.Reading.optional(json["company"]),
            blog: try GitHub.Reading.optional(json["blog"]),
            location: try GitHub.Reading.optional(json["location"]),
            repositories: try GitHub.Reading.count(json["public_repos"]),
            gists: try GitHub.Reading.count(json["public_gists"]),
            followers: try GitHub.Reading.count(json["followers"]),
            following: try GitHub.Reading.count(json["following"]),
            created: try GitHub.Reading.time(json["created_at"]),
            updated: try GitHub.Reading.time(json["updated_at"])
        )
    }
}

extension GitHub.User.Profile: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
