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
