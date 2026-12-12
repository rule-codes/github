public import HTTP
public import HTTP_Router_Interface
public import Interface

extension GitHub {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    @frozen public struct Repositories: Repositories.Interface, Sendable {
        public protocol Interface {
            func metadata(_ repository: GitHub.Repository.Slug) async throws(GitHub.Failure) -> GitHub.Repository.Metadata

            func content(
                _ repository: GitHub.Repository.Slug,
                path: GitHub.Repository.Path
            ) async throws(GitHub.Failure) -> GitHub.Repository.Entry

            func stargazers(
                _ page: GitHub.Repository.Stargazers
            ) async throws(GitHub.Failure) -> GitHub.List<GitHub.Repository.Stargazers, GitHub.Repository.Stargazer>

            func views(
                _ repository: GitHub.Repository.Slug,
                per interval: GitHub.Traffic.Interval?
            ) async throws(GitHub.Failure) -> GitHub.Traffic.Views

            func clones(
                _ repository: GitHub.Repository.Slug,
                per interval: GitHub.Traffic.Interval?
            ) async throws(GitHub.Failure) -> GitHub.Traffic.Clones

            func paths(_ repository: GitHub.Repository.Slug) async throws(GitHub.Failure) -> GitHub.Items<GitHub.Traffic.Path>

            func referrers(_ repository: GitHub.Repository.Slug) async throws(GitHub.Failure) -> GitHub.Items<GitHub.Traffic.Referrer>
        }
    }
}

extension GitHub.Repositories: HTTP.Interface {}
