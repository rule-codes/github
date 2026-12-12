extension GitHub {
    @frozen public struct Message: Hashable, Sendable {
        public var message: String
        public var documentation: String?
        public var type: String?

        public init(message: String, documentation: String? = nil, type: String? = nil) {
            self.message = message
            self.documentation = documentation
            self.type = type
        }
    }
}
