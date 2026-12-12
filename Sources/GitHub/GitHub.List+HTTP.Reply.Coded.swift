public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_Reply

extension GitHub.List: HTTP.Reply.Coded {
    public static var reply: Reply { Reply() }
}
