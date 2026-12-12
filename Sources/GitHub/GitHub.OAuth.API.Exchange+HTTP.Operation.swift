public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_JSON
public import HTTP_Router_Reply
import IETF_RFC_9110
import JSON

extension GitHub.OAuth.API.Exchange: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .post
        "login/oauth/access_token"
        HTTP.Header.Exact(.init(unchecked: "Accept"), .init(unchecked: "application/json"))
        HTTP.Body.json(GitHub.OAuth.Exchange.self)
    }

    public static var reply: HTTP.Reply.Answer<HTTP.Reply.JSON<GitHub.Coder<GitHub.OAuth.Token>>, GitHub.OAuth.Exchange.Refusal> {
        .init(HTTP.Reply.JSON(GitHub.OAuth.Token.coder), or: GitHub.OAuth.Exchange.Refusal())
    }
}
