extension GitHub.Workflow.Run.Job {
    // UNFROZEN: GitHub may add values to this list.
    public enum Conclusion: String, CaseIterable, Hashable, Sendable {
        case success
        case failure
        case cancelled
        case skipped
        case neutral
        case timedOut = "timed_out"
        case actionRequired = "action_required"
    }
}
