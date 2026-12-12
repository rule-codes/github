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
    func `Project AddItem and Workflow.Run.Job id construct cleanly`() {
        let add = GitHub.Project.AddItem(projectNodeID: "PVT_1", contentNodeID: "I_1")
        #expect(add.projectNodeID == "PVT_1")
        #expect(GitHub.Project.AddItem.mutation.contains("addProjectV2ItemById"))

        let job = GitHub.Workflow.Run.Job(id: 42, name: "build")
        #expect(job.id == 42)
        #expect(job.name == "build")
    }
}
