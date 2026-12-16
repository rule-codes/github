public import HTTP
public import HTTP_Router_Interface
public import Interface

extension GitHub {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    @frozen public struct Issues: Issues.Interface, Sendable {
        public protocol Interface {
            func comment(_ repository: GitHub.Repository.Slug, number: Int, _ note: GitHub.Issue.Note) async throws(GitHub.Failure)

            func update(_ repository: GitHub.Repository.Slug, number: Int, _ change: GitHub.Issue.Change) async throws(GitHub.Failure)

            func read(_ repository: GitHub.Repository.Slug, number: Int) async throws(GitHub.Failure) -> GitHub.Issue.Summary

            func open(_ repository: GitHub.Repository.Slug, _ issue: GitHub.Issue.Draft) async throws(GitHub.Failure) -> GitHub.Issue.Summary

            func comments(
                _ page: GitHub.Issue.Comments
            ) async throws(GitHub.Failure) -> GitHub.List<GitHub.Issue.Comments, GitHub.Issue.Comments.Entry>
        }
    }
}

extension GitHub.Issues: HTTP.Interface {}
