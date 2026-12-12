import GitHub
import HTTP
import HTTP_Router
import HTTP_Router_Interface
import IETF_RFC_9110
import Interface
import Interface_Test_Support
import Testing

extension GitHub.Webhook {
    @Suite
    struct Test {
        @Suite
        struct Integration {}
    }
}

extension GitHub.Webhook.Test.Integration {
    static let secret = "invented"

    static let payload = #"{"ref":"refs/heads/main","after":"abc","repository":{"full_name":"rule-codes/github","private":false,"default_branch":"main"}}"#

    static func served(into pushes: Interface.Recording<GitHub.Webhook.Push>) -> GitHub.Webhook {
        GitHub.Webhook(deliver: { delivery throws(GitHub.Failure) in
            do throws(GitHub.Webhook.Failure) {
                pushes.record(try delivery.push(secret: secret))
            } catch {
                throw .refused(.init(message: "signature"), .badRequest)
            }
        })
    }

    @Test
    func `a signed delivery printed by the webhook's router is answered by the served interface`() async throws {
        let pushes = Interface.Recording<GitHub.Webhook.Push>()
        let signature = GitHub.Webhook.Signature(of: Array(Self.payload.utf8), secret: Self.secret)
        let request = try GitHub.Webhook.router.request(for: .deliver(Self.payload, signature: signature, event: .push))

        #expect(request.target.reference == "/webhook")
        #expect(request.headers[GitHub.Webhook.Signature.field].first?.text == signature.text)
        #expect(request.headers[GitHub.Webhook.Event.field].first?.text == "push")
        #expect(await HTTP.answer(request, with: Self.served(into: pushes)).status == .noContent)
        #expect(
            pushes.calls == [GitHub.Webhook.Push(ref: "refs/heads/main", after: "abc", repository: .init(owner: "rule-codes", name: "github"), private: false, branch: "main")]
        )
    }

    @Test
    func `a delivery whose body was changed is refused and reaches no one`() async throws {
        let pushes = Interface.Recording<GitHub.Webhook.Push>()
        let signature = GitHub.Webhook.Signature(of: Array(Self.payload.utf8), secret: Self.secret)
        let request = try GitHub.Webhook.router.request(for: .deliver(Self.payload + " ", signature: signature, event: .push))

        #expect(await HTTP.answer(request, with: Self.served(into: pushes)).status == .badRequest)
        #expect(pushes.isEmpty)
    }

    @Test
    func `a delivery posted where a product mounts the webhook is answered, and another method is not allowed`() async throws {
        let pushes = Interface.Recording<GitHub.Webhook.Push>()
        let signature = GitHub.Webhook.Signature(of: Array(Self.payload.utf8), secret: Self.secret)
        let printed = try GitHub.Webhook.router.request(for: .deliver(Self.payload, signature: signature, event: .push))
        let mounted = HTTP.Router.Request(method: .post, target: .init(unchecked: "/hooks/github"), headers: printed.headers, content: printed.content)

        #expect(await GitHub.Webhook.answer(mounted, with: Self.served(into: pushes)).status == .noContent)
        #expect(pushes.calls.count == 1)
        let fetched = HTTP.Router.Request(method: .get, target: .init(unchecked: "/hooks/github"), headers: printed.headers, content: nil)
        #expect(await GitHub.Webhook.answer(fetched, with: Self.served(into: pushes)).status == .methodNotAllowed)
        #expect(pushes.calls.count == 1)
    }
}
