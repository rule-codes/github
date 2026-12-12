import IETF_RFC_3986
public import JSON

extension GitHub.Traffic.Path: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([
            ("path", .string("\(value.path)")),
            ("title", .string(value.title)),
            ("count", .number(value.count)),
            ("uniques", .number(value.uniques)),
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        let text = try GitHub.Reading.text(json["path"])
        let path: IETF.RFC.`3986`.URI.Path
        do throws(IETF.RFC.`3986`.URI.Path.Error) {
            path = try IETF.RFC.`3986`.URI.Path(text)
        } catch {
            throw .typeMismatch(expected: "path", got: text)
        }
        return Self(
            path: path,
            title: try GitHub.Reading.text(json["title"]),
            count: try GitHub.Reading.count(json["count"]),
            uniques: try GitHub.Reading.count(json["uniques"])
        )
    }
}

extension GitHub.Traffic.Path: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}

extension GitHub.Traffic.Path: GitHub.Listed {}
