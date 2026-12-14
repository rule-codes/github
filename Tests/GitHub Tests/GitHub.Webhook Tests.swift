import GitHub
import Testing

@Suite
struct `GitHub.Webhook Tests` {

    @Test
    func `verifies X-Hub-Signature-256 against the body and the secret`() {
        let body = Array("{}".utf8)
        let header = GitHub.Webhook.Signature(of: body, secret: "Jefe").text
        #expect(GitHub.Webhook.Signature.verifies(header, body: body, secret: "Jefe"))
        #expect(!GitHub.Webhook.Signature.verifies(header, body: body, secret: "jefe"))
        #expect(!GitHub.Webhook.Signature.verifies("sha1=abcd", body: body, secret: "Jefe"))
        #expect(!GitHub.Webhook.Signature.verifies("sha256=zzzz", body: body, secret: "Jefe"))
    }

    @Test
    func `Project Addition and Workflow.Run.Job id construct cleanly`() {
        let add = GitHub.Project.Addition(project: "PVT_1", content: "I_1")
        #expect(add.project == "PVT_1")
        #expect(GitHub.Project.Addition.mutation.contains("addProjectV2ItemById"))

        let job = GitHub.Workflow.Run.Job(id: 42, name: "build")
        #expect(job.id == 42)
        #expect(job.name == "build")
    }

    static func run(repository: String = "octo/widgets", head: String = "0123456789abcdef0123456789abcdef01234567", id: String = "42") -> [UInt8] {
        Array(
            """
            {"action":"completed","workflow_run":{"id":\(id),"name":"CI","html_url":"https://github.com/octo/widgets/actions/runs/42",\
            "head_branch":"main","head_sha":"\(head)","event":"push","conclusion":"failure","display_title":"Add a widget"},\
            "repository":{"full_name":"\(repository)","private":false}}
            """.utf8
        )
    }

    @Test func `a workflow_run delivery is read as it stands`() {
        let run = GitHub.Webhook.Run(Self.run())
        #expect(
            run
                == GitHub.Webhook.Run(
                    action: "completed",
                    repository: GitHub.Repository.Slug("octo/widgets")!,
                    private: false,
                    id: 42,
                    workflow: "CI",
                    address: "https://github.com/octo/widgets/actions/runs/42",
                    branch: "main",
                    head: "0123456789abcdef0123456789abcdef01234567",
                    event: "push",
                    conclusion: "failure",
                    title: "Add a widget"
                )
        )
    }

    @Test func `a workflow_run delivery that does not say is private`() {
        let body = Array(#"{"action":"requested","workflow_run":{"id":7,"name":"CI","head_sha":"\#(String(repeating: "ab", count: 32))"},"repository":{"full_name":"octo/widgets"}}"#.utf8)
        let run = GitHub.Webhook.Run(body)
        #expect(run?.private == true)
        #expect(run?.conclusion.isEmpty == true && run?.branch.isEmpty == true && run?.title.isEmpty == true)
    }

    @Test(arguments: ["octo/../etc", "octo/..", "octo", "octo/wid gets", "octo/wid?gets", "/widgets"])
    func `a workflow_run delivery with a repository name GitHub does not write is not read`(repository: String) {
        #expect(GitHub.Webhook.Run(Self.run(repository: repository)) == nil)
    }

    @Test func `a workflow_run delivery with a commit that is not lowercase hexadecimal, or no run id, is not read`() {
        #expect(GitHub.Webhook.Run(Self.run(head: "ABCDEF")) == nil)
        #expect(GitHub.Webhook.Run(Self.run(head: "main; rm")) == nil)
        #expect(GitHub.Webhook.Run(Self.run(head: "")) == nil)
        #expect(GitHub.Webhook.Run(Self.run(head: "abc123")) == nil)
        #expect(GitHub.Webhook.Run(Self.run(head: String(repeating: "a", count: 41))) == nil)
        #expect(GitHub.Webhook.Run(Self.run(id: "-1")) == nil)
        #expect(GitHub.Webhook.Run(Self.run(id: "\"42\"")) == nil)
        #expect(GitHub.Webhook.Run(Array("not json".utf8)) == nil)
    }

    @Test func `an issues delivery is read, and one with a node id GitHub does not write is not`() {
        func body(_ node: String) -> [UInt8] {
            Array(#"{"action":"opened","issue":{"number":12,"node_id":"\#(node)"},"repository":{"full_name":"octo/widgets","name":"widgets"}}"#.utf8)
        }
        #expect(GitHub.Webhook.Issue(body("I_kwDOA-b_c9=")) == GitHub.Webhook.Issue(action: "opened", repository: GitHub.Repository.Slug("octo/widgets")!, node: "I_kwDOA-b_c9=", number: 12))
        #expect(GitHub.Webhook.Issue(body("I_kw\\\"}")) == nil)
        #expect(GitHub.Webhook.Issue(body("")) == nil)
        #expect(GitHub.Webhook.Issue(Array("[]".utf8)) == nil)
    }

    @Test func `a signature is the HMAC-SHA-256 of the body with the secret`() {
        let body = Array("what do ya want for nothing?".utf8)
        let signature = "sha256=5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843"
        #expect(GitHub.Webhook.Signature(of: body, secret: "Jefe").text == signature)
        #expect(GitHub.Webhook.Signature.verifies(signature, body: body, secret: "Jefe"))
        #expect(!GitHub.Webhook.Signature.verifies(signature, body: body, secret: "jefe"))
        #expect(!GitHub.Webhook.Signature.verifies(signature, body: body + [0x20], secret: "Jefe"))
        #expect(!GitHub.Webhook.Signature.verifies("sha256=00", body: body, secret: "Jefe"))
        #expect(!GitHub.Webhook.Signature.verifies("", body: body, secret: "Jefe"))
    }

    @Test func `a push delivery is read, and says whether it went to the default branch`() {
        func push(ref: String, private: String = #","private":false"#, name: String = "octo/widgets") -> [UInt8] {
            Array(#"{"ref":"\#(ref)","after":"0123456789abcdef0123456789abcdef01234567","repository":{"full_name":"\#(name)","default_branch":"main"\#(`private`)}}"#.utf8)
        }
        let read = GitHub.Webhook.Push(push(ref: "refs/heads/main"))
        #expect(
            read
                == GitHub.Webhook.Push(
                    ref: "refs/heads/main",
                    after: "0123456789abcdef0123456789abcdef01234567",
                    repository: GitHub.Repository.Slug("octo/widgets")!,
                    private: false,
                    branch: "main"
                )
        )
        #expect(read?.isDefault == true)
        #expect(GitHub.Webhook.Push(push(ref: "refs/heads/other"))?.isDefault == false)
        #expect(GitHub.Webhook.Push(push(ref: "refs/tags/main"))?.isDefault == false)
        #expect(GitHub.Webhook.Push(push(ref: "refs/heads/main", private: ""))?.private == true)
        #expect(GitHub.Webhook.Push(push(ref: "refs/heads/main", name: "octo/..")) == nil)
        #expect(GitHub.Webhook.Push(Array("not json".utf8)) == nil)
    }
}
