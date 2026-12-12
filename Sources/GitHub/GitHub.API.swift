public import HTTP
public import HTTP_Router_Interface
public import Interface

extension GitHub {
    @Interface
    @frozen public struct API: API.Interface, Sendable {
        public protocol Interface {
            var organizations: GitHub.Organizations { get }
            var owners: GitHub.Owners { get }
            var repositories: GitHub.Repositories { get }
            var branches: GitHub.Branches { get }
            var issues: GitHub.Issues { get }
            var workflows: GitHub.Workflows { get }
            var user: GitHub.User.API { get }
            var projects: GitHub.Projects { get }
            var oauth: GitHub.OAuth.API { get }
        }
    }
}

extension GitHub.API: HTTP.Interface {}
