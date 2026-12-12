public import IETF_RFC_3986

extension GitHub.Workflow.Run.Job.Log {
    @frozen public enum Answer: Hashable, Sendable {
        case text(String)
        case moved(IETF.RFC.`3986`.URI)
    }
}
