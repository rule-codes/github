public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_JSON
public import HTTP_Router_Reply
import IETF_RFC_9110
import JSON

extension GitHub.Owners.Repositories: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .post
        "graphql"
        GitHub.Owner.Repositories.Part()
    }

    public static var reply: HTTP.Reply.Answer<HTTP.Reply.JSON<GitHub.Coder<GitHub.Owner.Repositories.Page>>, GitHub.Project.Refusal> {
        .init(HTTP.Reply.JSON(GitHub.Owner.Repositories.Page.coder), or: GitHub.Project.Refusal())
    }
}
