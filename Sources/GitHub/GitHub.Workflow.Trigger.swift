public import JSON

extension GitHub.Workflow {
    @frozen public struct Trigger: Hashable, Sendable {
        public let ref: String
        public let inputs: [String: String]

        public init(ref: String, inputs: [String: String] = [:]) {
            self.ref = ref
            self.inputs = inputs
        }
    }
}

extension GitHub.Workflow.Trigger: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        var members: [(String, JSON)] = [("ref", .string(value.ref))]
        if !value.inputs.isEmpty {
            members.append(("inputs", .object(value.inputs.sorted { $0.key < $1.key }.map { ($0.key, JSON.string($0.value)) })))
        }
        return .object(members)
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        var inputs: [String: String] = [:]
        for (key, value) in json["inputs"].object ?? [] { inputs[key] = try GitHub.Reading.text(value) }
        let ref = try GitHub.Reading.text(json["ref"])
        guard !ref.isEmpty else { throw .typeMismatch(expected: "ref", got: ref) }
        return Self(ref: ref, inputs: inputs)
    }
}

extension GitHub.Workflow.Trigger: JSON.Coded {
    public static var coder: GitHub.Coder<Self> { GitHub.Coder() }
}
