import Tagged
import Testing

@testable import GitHub

enum `GitHub.Workflow.Dispatch Tests` {
    typealias Dispatch = GitHub.Workflow.Dispatch
    typealias Identifier = GitHub.Workflow.Identifier
}

extension `GitHub.Workflow.Dispatch Tests` {
    @Suite("`GitHub.Workflow.Dispatch Tests`.Unit")
    struct Unit {
        @Test
        func `The request retains the repository, workflow, ref and inputs`() {
            let repository = GitHub.Repository.Slug(owner: .init("acme"), name: .init("widgets"))
            let dispatch = Dispatch(
                repository: repository,
                workflow: .file("release.yml"),
                ref: "main",
                inputs: ["version": "1.2.0"]
            )

            #expect(dispatch.repository.description == "acme/widgets")
            #expect(dispatch.workflow == .file("release.yml"))
            #expect(dispatch.ref == "main")
            #expect(dispatch.inputs == ["version": "1.2.0"])
        }

        @Test
        func `A request has no inputs unless given`() {
            let repository = GitHub.Repository.Slug(owner: .init("acme"), name: .init("widgets"))
            #expect(Dispatch(repository: repository, workflow: .id(.init(7)), ref: "main").inputs.isEmpty)
        }

        @Test
        func `A workflow identifier reads as its path segment`() {
            #expect(Identifier.id(.init(161335)).description == "161335")
            #expect(Identifier.file("ci.yml").description == "ci.yml")
        }
    }
}
