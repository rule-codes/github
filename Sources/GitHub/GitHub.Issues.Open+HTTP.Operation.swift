public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_JSON
import HTTP_Router_Reply
import IETF_RFC_9110
import JSON

extension GitHub.Issues.Open: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .post
        "repos"
        GitHub.Repository.Slug.Part()
        "issues"
        HTTP.Body.json(GitHub.Issue.Draft.self)
    }
}
