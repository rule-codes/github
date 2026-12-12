extension GitHub.Workflow.Run {
    // UNFROZEN: GitHub may add values to this list.
    public enum Status: String, CaseIterable, Hashable, Sendable {
        case requested
        case queued
        case inProgress = "in_progress"
        case waiting
        case pending
        case completed
    }
}
