public import HTTP
public import HTTP_Router_Interface
public import Interface

extension GitHub {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    @frozen public struct Organizations: Organizations.Interface, Sendable {
        public protocol Interface {
            func repositories(
                _ page: GitHub.Organization.Repositories
            ) async throws(GitHub.Failure) -> GitHub.List<GitHub.Organization.Repositories, GitHub.Repository.Summary>
        }
    }
}

extension GitHub.Organizations: HTTP.Interface {}
