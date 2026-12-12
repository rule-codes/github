public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
import HTTP_Router_JSON
import IETF_RFC_9110
import JSON

extension GitHub.Branches.Delete: HTTP.Acknowledged {
    public static var route: HTTP.Route<Input> {
        .delete
        "repos"
        GitHub.Repository.Slug.Part()
        "git/refs/heads"
        GitHub.Branch.Part()
    }
}
