public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
import HTTP_Router_JSON
import IETF_RFC_9110
import JSON

extension GitHub.Workflows.Dispatch: HTTP.Acknowledged {
    public static var route: HTTP.Route<Input> {
        .post
        "repos"
        GitHub.Repository.Slug.Part()
        "actions/workflows"
        GitHub.Workflow.Identifier.Part()
        "dispatches"
        HTTP.Body.json(GitHub.Workflow.Trigger.self)
    }
}
