import Tagged
import Testing

@testable import GitHub

enum `GitHub.Repository.Workflow.Dispatch Tests` {
    typealias Identifier = GitHub.Repository.Workflow.Identifier
    typealias Operation = GitHub.Repository.Workflow.Dispatch.Operation
    typealias Request = GitHub.Repository.Workflow.Dispatch.Request
}

extension `GitHub.Repository.Workflow.Dispatch Tests` {
    @Suite("`GitHub.Repository.Workflow.Dispatch Tests`.Unit")
    struct Unit {
        @Test
        func `The request retains the repository, workflow, ref and inputs`() {
            let repository: GitHub.Repository.Slug = "acme/widgets"
            let request = Request(
                repository: repository,
                workflow: .file("release.yml"),
                ref: "main",
                inputs: ["version": "1.2.0"]
            )

            #expect(request.repository.description == "acme/widgets")
            #expect(request.workflow == .file("release.yml"))
            #expect(request.ref == "main")
            #expect(request.inputs == ["version": "1.2.0"])
            #expect(Operation(request: request).request == request)
        }

        @Test
        func `A request has no inputs unless given`() {
            let repository: GitHub.Repository.Slug = "acme/widgets"
            #expect(Request(repository: repository, workflow: .id(.init(7)), ref: "main").inputs.isEmpty)
        }

        @Test
        func `A workflow identifier reads as its path segment`() {
            #expect(Identifier.id(.init(161335)).description == "161335")
            #expect(Identifier.file("ci.yml").description == "ci.yml")
        }
    }
}
