public import JSON

extension GitHub.Items: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        .array(value.items.map { Item.serialize($0) })
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        var items: [Item] = []
        for element in try GitHub.Reading.array(json) {
            items.append(try Item.deserialize(element))
        }
        return Self(items)
    }
}

extension GitHub.Items: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
