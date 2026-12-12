public import HTTP
public import HTTP_Router_Interface
public import Interface

extension GitHub {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    @frozen public struct Branches: Branches.Interface, Sendable {
        public protocol Interface {
            func list(
                _ page: GitHub.Branch.Page
            ) async throws(GitHub.Failure) -> GitHub.List<GitHub.Branch.Page, GitHub.Branch.Summary>

            func head(_ repository: GitHub.Repository.Slug, name: GitHub.Branch.Name) async throws(GitHub.Failure) -> GitHub.Branch.Head

            func compare(_ comparison: GitHub.Branch.Compare) async throws(GitHub.Failure) -> GitHub.Branch.Comparison

            func delete(_ repository: GitHub.Repository.Slug, name: GitHub.Branch.Name) async throws(GitHub.Failure)
        }
    }
}

extension GitHub.Branches: HTTP.Interface {}
