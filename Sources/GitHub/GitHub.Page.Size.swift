extension GitHub.Page {
    @frozen public struct Size: Equatable, Hashable, Sendable {

        public let rawValue: UInt

        public init?(rawValue: UInt) {
            guard (1...100).contains(rawValue) else { return nil }
            self.rawValue = rawValue
        }

        private init(validated rawValue: UInt) {
            self.rawValue = rawValue
        }
    }
}

extension GitHub.Page.Size {
    public static let maximum = Self(validated: 100)
}

extension GitHub.Page.Size: CustomStringConvertible {
    public var description: String { "\(self.rawValue)" }
}

extension GitHub.Page.Size {
    var count: Int { Int(self.rawValue) }
}

extension GitHub.Page.Size: LosslessStringConvertible {
    public init?(_ description: String) {
        guard let value = UInt(description) else { return nil }
        self.init(rawValue: value)
    }
}
