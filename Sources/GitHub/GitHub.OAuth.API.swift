public import HTTP
public import HTTP_Router_Interface
public import Interface

extension GitHub.OAuth {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    @frozen public struct API: API.Interface, Sendable {
        public protocol Interface {
            func exchange(_ exchange: GitHub.OAuth.Exchange) async throws(GitHub.Failure) -> GitHub.OAuth.Token
        }
    }
}

extension GitHub.OAuth.API: HTTP.Interface {}
