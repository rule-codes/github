extension GitHub.Workflow.Run.Job {
    @frozen public struct Log: Equatable, Hashable, Sendable {
        public let repository: GitHub.Repository.Slug
        public let job: UInt64

        public init(repository: GitHub.Repository.Slug, job: UInt64) {
            self.repository = repository
            self.job = job
        }
    }
}
