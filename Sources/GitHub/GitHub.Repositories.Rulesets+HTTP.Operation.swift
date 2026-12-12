public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_JSON
import HTTP_Router_Reply
import IETF_RFC_9110
import JSON

extension GitHub.Repositories.Rulesets: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .get
        "repos"
        GitHub.Repository.Slug.Part()
        "rulesets"
        HTTP.Query.Field<Bool>("includes_parents")
    }
}
