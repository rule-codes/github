public import HTTP
public import HTTP_Router_Interface
public import Interface

extension GitHub.User {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    @frozen public struct API: API.Interface, Sendable {
        public protocol Interface {
            func profile() async throws(GitHub.Failure) -> GitHub.User.Profile

            func emails() async throws(GitHub.Failure) -> GitHub.Items<GitHub.User.Email>

            func repositories(
                _ page: GitHub.User.Repositories
            ) async throws(GitHub.Failure) -> GitHub.List<GitHub.User.Repositories, GitHub.Repository.Metadata>
        }
    }
}

extension GitHub.User.API: HTTP.Interface {}
