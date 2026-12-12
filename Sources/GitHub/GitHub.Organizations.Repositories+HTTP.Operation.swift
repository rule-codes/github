public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
import HTTP_Router_JSON
import HTTP_Router_Reply
import IETF_RFC_9110
import JSON

extension GitHub.Organizations.Repositories: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .get
        GitHub.Organization.Repositories.Part()
    }
}
