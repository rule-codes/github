extension GitHub.OAuth {
    @frozen public struct Token: Equatable, Hashable, Sendable {
        public let value: String
        public let type: String
        public let scope: String

        public init(value: String, type: String, scope: String) {
            self.value = value
            self.type = type
            self.scope = scope
        }
    }
}
