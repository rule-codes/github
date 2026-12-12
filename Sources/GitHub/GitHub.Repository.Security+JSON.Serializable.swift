public import JSON

extension GitHub.Repository.Security: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .object([("secret_scanning", .object([("status", .string(value.isScanning ? "enabled" : "disabled"))]))])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        Self(isScanning: try GitHub.Reading.text(json["secret_scanning"]["status"]) == "enabled")
    }
}
