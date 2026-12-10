import GitHub
import Testing

@Suite
struct `GitHub.Webhook Tests` {

    @Test
    func `parses and verifies X-Hub-Signature-256 in constant time`() {
        let digest = [UInt8](repeating: 0xab, count: 32)
        let header = "sha256=" + String(repeating: "ab", count: 32)
        #expect(GitHub.Webhook.verify(signature: header, expected: digest))

        var wrong = digest
        wrong[31] ^= 0x01
        #expect(!GitHub.Webhook.verify(signature: header, expected: wrong))
        #expect(!GitHub.Webhook.verify(signature: "sha1=abcd", expected: digest))
        #expect(!GitHub.Webhook.verify(signature: "sha256=zzzz", expected: digest))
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
