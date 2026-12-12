public import JSON
import Tagged

extension GitHub.Branch.Head: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("name", .string(value.name.underlying)),
            ("commit", .object([("sha", .string(value.commit)), ("commit", .object([("tree", .object([("sha", .string(value.tree))]))]))])),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(
            name: .init(try GitHub.Reading.text(json["name"])),
            commit: try GitHub.Reading.text(json["commit"]["sha"]),
            tree: try GitHub.Reading.text(json["commit"]["commit"]["tree"]["sha"])
        )
    }
}

extension GitHub.Branch.Head: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
