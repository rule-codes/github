public import IETF_RFC_9110

extension GitHub.Webhook {
    @frozen public struct Event: RawRepresentable, Hashable, Sendable {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension GitHub.Webhook.Event: LosslessStringConvertible {
    public init?(_ description: String) {
        guard !description.isEmpty else { return nil }
        self.init(rawValue: description)
    }

    public var description: String { rawValue }
}

extension GitHub.Webhook.Event: ExpressibleByStringLiteral {
    public init(stringLiteral value: String) {
        self.init(rawValue: value)
    }
}

extension GitHub.Webhook.Event {
    public static var push: Self { "push" }
    public static var issues: Self { "issues" }
    public static var run: Self { "workflow_run" }
    public static var ping: Self { "ping" }

    public static var field: IETF.RFC.`9110`.Field.Name { .init(unchecked: GitHub.Webhook.eventHeader) }
}
