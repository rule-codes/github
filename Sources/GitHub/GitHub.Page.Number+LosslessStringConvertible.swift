extension GitHub.Page.Number: LosslessStringConvertible {
    public init?(_ description: String) {
        guard let value = UInt(description) else { return nil }
        self.init(rawValue: value)
    }
}

extension GitHub.Page.Size: LosslessStringConvertible {
    public init?(_ description: String) {
        guard let value = UInt(description) else { return nil }
        self.init(rawValue: value)
    }
}
