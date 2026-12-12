public import JSON

extension GitHub {
    public protocol Listed: JSON.Coded, Hashable, Sendable {
        static var member: String? { get }
    }
}

extension GitHub.Listed {
    public static var member: String? { nil }
}
