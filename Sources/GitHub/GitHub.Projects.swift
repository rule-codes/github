public import HTTP
public import HTTP_Router_Interface
public import Interface

extension GitHub {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    @frozen public struct Projects: Projects.Interface, Sendable {
        public protocol Interface {
            func add(_ item: GitHub.Project.Addition) async throws(GitHub.Failure) -> GitHub.Project.Item
        }
    }
}

extension GitHub.Projects: HTTP.Interface {}
