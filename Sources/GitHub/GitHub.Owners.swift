public import HTTP
public import HTTP_Router_Interface
public import Interface

extension GitHub {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    @frozen public struct Owners: Owners.Interface, Sendable {
        public protocol Interface {
            func repositories(_ page: GitHub.Owner.Repositories) async throws(GitHub.Failure) -> GitHub.Owner.Repositories.Page
        }
    }
}

extension GitHub.Owners: HTTP.Interface {}
