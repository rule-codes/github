public import HTTP
public import HTTP_Router_Interface
public import Interface

extension GitHub {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    @frozen public struct Workflows: Workflows.Interface, Sendable {
        public protocol Interface {
            func dispatch(
                _ repository: GitHub.Repository.Slug,
                workflow: GitHub.Workflow.Identifier,
                _ trigger: GitHub.Workflow.Trigger
            ) async throws(GitHub.Failure)

            func jobs(
                _ page: GitHub.Workflow.Run.Jobs
            ) async throws(GitHub.Failure) -> GitHub.List<GitHub.Workflow.Run.Jobs, GitHub.Workflow.Run.Job>

            func runs(
                _ page: GitHub.Workflow.Runs
            ) async throws(GitHub.Failure) -> GitHub.List<GitHub.Workflow.Runs, GitHub.Workflow.Run.Summary>

            func branch(
                _ page: GitHub.Repository.Runs
            ) async throws(GitHub.Failure) -> GitHub.List<GitHub.Repository.Runs, GitHub.Workflow.Run.Summary>

            func summary(_ repository: GitHub.Repository.Slug, run: UInt64) async throws(GitHub.Failure) -> GitHub.Workflow.Run.Summary

            func log(_ repository: GitHub.Repository.Slug, job: UInt64) async throws(GitHub.Failure) -> GitHub.Workflow.Run.Job.Log.Answer
        }
    }
}

extension GitHub.Workflows: HTTP.Interface {}
