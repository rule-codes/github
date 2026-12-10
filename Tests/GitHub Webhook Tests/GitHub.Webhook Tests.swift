import GitHub
import GitHub_Webhook
import Testing

@Suite struct `GitHub.Webhook Tests` {
    static func run(repository: String = "octo/widgets", head: String = "0123456789abcdef0123456789abcdef01234567", id: String = "42") -> [UInt8] {
        Array(
            """
            {"action":"completed","workflow_run":{"id":\(id),"name":"CI","html_url":"https://github.com/octo/widgets/actions/runs/42",\
            "head_branch":"main","head_sha":"\(head)","event":"push","conclusion":"failure"},\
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
                    conclusion: "failure"
                )
        )
    }

    @Test func `a workflow_run delivery that does not say is private`() {
        let body = Array(#"{"action":"requested","workflow_run":{"id":7,"name":"CI","head_sha":"\#(String(repeating: "ab", count: 32))"},"repository":{"full_name":"octo/widgets"}}"#.utf8)
        let run = GitHub.Webhook.Run(body)
        #expect(run?.private == true)
        #expect(run?.conclusion == "" && run?.branch == "")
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
}
