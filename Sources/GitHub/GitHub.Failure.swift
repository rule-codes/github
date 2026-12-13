public import IETF_RFC_9110

extension GitHub {
    @frozen public enum Failure: Swift.Error, Hashable, Sendable {
        case refused(GitHub.Message?, IETF.RFC.`9110`.Status)
        case forbidden(GitHub.OAuth.Exchange.Error)
        case query([GitHub.Message])
        case unreachable
        case unreadable
        case unprintable
    }
}
