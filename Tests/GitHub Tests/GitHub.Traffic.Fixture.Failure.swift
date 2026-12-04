@testable import GitHub

extension GitHub.Traffic.Fixture {
    enum Failure: Swift.Error, Equatable, Sendable {
        case expected
    }
}
