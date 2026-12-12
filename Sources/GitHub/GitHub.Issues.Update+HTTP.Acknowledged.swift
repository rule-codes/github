public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
import HTTP_Router_JSON
import IETF_RFC_9110
import JSON

extension GitHub.Issues.Update: HTTP.Acknowledged {
    public static var route: HTTP.Route<Input> {
        .patch
        "repos"
        GitHub.Repository.Slug.Part()
        "issues"
        \.number
        HTTP.Body.json(GitHub.Issue.Change.self)
    }
}
