public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_JSON
public import HTTP_Router_Reply
import IETF_RFC_9110
import JSON

extension GitHub.Projects.Add: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .post
        "graphql"
        HTTP.Body.json(GitHub.Project.AddItem.self)
    }

    public static var reply: HTTP.Reply.Answer<HTTP.Reply.JSON<GitHub.Coder<GitHub.Project.Item>>, GitHub.Project.Refusal> {
        .init(HTTP.Reply.JSON(GitHub.Project.Item.coder), or: GitHub.Project.Refusal())
    }
}
