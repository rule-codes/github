#if HTTPClient
    import GitHub
    import HTTP
    import HTTP_Client
    import HTTP_Client_Interface
    import HTTP_Router_Interface
    import IETF_RFC_9110

    extension GitHub.API {
        static func legacy(_ http: HTTP.Client, token: String) -> GitHub.API? {
            guard let client = try? GitHub.client(token: token, agent: "swift-github", version: "2022-11-28", over: http) else { return nil }
            return GitHub.API(over: client)
        }
    }

    extension GitHub.Failure {
        var cancelled: Bool { self == .unreachable && Task<Never, Never>.isCancelled }

        var code: UInt16? {
            guard case .refused(_, let status) = self else { return nil }
            return UInt16(status.code)
        }

        var page: Either<Async.Lifecycle.Error, GitHub.Page.Error> {
            if cancelled { return .left(.cancelled) }
            switch self {
            case .unreachable, .unprintable: return .right(.transport)
            case .unreadable: return .right(.malformedResponse)
            default: break
            }
            switch code {
            case 401: return .right(.authentication)
            case 403: return .right(.forbidden)
            default: return .right(.rejected)
            }
        }

        var branch: Either<Async.Lifecycle.Error, GitHub.Branch.Error> {
            if cancelled { return .left(.cancelled) }
            switch self {
            case .unreachable, .unprintable: return .right(.transport)
            case .unreadable: return .right(.malformedResponse)
            default: break
            }
            switch code {
            case 401: return .right(.authentication)
            case 403: return .right(.forbidden)
            case 404, 410: return .right(.notFound)
            case 422: return .right(.unprocessable)
            default: return .right(.rejected)
            }
        }

        var issue: Either<Async.Lifecycle.Error, GitHub.Issue.Error> {
            if cancelled { return .left(.cancelled) }
            switch self {
            case .unreachable, .unprintable: return .right(.transport)
            case .unreadable: return .right(.malformedResponse)
            default: break
            }
            switch code {
            case 401: return .right(.authentication)
            case 403: return .right(.forbidden)
            case 404, 410: return .right(.notFound)
            case 422: return .right(.unprocessable)
            default: return .right(.rejected)
            }
        }

        var dispatch: Either<Async.Lifecycle.Error, GitHub.Workflow.Dispatch.Error> {
            if cancelled { return .left(.cancelled) }
            switch self {
            case .unreachable, .unreadable, .unprintable: return .right(.transport)
            default: break
            }
            switch code {
            case 401: return .right(.authentication)
            case 403: return .right(.forbidden)
            case 404: return .right(.notFound)
            case 422: return .right(.unprocessable)
            default: return .right(.rejected)
            }
        }

        var log: Either<Async.Lifecycle.Error, GitHub.Workflow.Run.Job.Log.Error> {
            if cancelled { return .left(.cancelled) }
            switch self {
            case .unreachable, .unprintable: return .right(.transport)
            case .unreadable: return .right(.malformedResponse)
            default: break
            }
            switch code {
            case 401: return .right(.authentication)
            case 403: return .right(.forbidden)
            case 404, 410: return .right(.notFound)
            default: return .right(.rejected)
            }
        }

        var run: Either<Async.Lifecycle.Error, GitHub.Workflow.Run.Error> {
            if cancelled { return .left(.cancelled) }
            switch self {
            case .unreachable, .unprintable: return .right(.transport)
            case .unreadable: return .right(.malformedResponse)
            default: break
            }
            switch code {
            case 401: return .right(.authentication)
            case 403: return .right(.forbidden)
            case 404, 410: return .right(.notFound)
            default: return .right(.rejected)
            }
        }

        var project: Either<Async.Lifecycle.Error, GitHub.Project.Error> {
            if cancelled { return .left(.cancelled) }
            switch self {
            case .refused(let message, let status):
                let reason = "GitHub answered \(status.code) \((message?.message ?? "").prefix(300))"
                return .right(status.code == 401 || status.code == 403 ? .forbidden(reason) : .transport(reason))

            case .query(let messages):
                let reason = "GitHub answered 200 " + messages.map(\.message).joined(separator: "; ").prefix(300)
                return .right(messages.contains { $0.type == "FORBIDDEN" } ? .forbidden(reason) : .graphql(reason))

            case .denied(let denial):
                return .right(.transport(denial.error))

            case .unreachable:
                return .right(.transport("GitHub could not be reached"))

            case .unprintable:
                return .right(.transport("the request could not be written"))

            case .unreadable:
                return .right(.graphql("the answer could not be read"))
            }
        }
    }
#endif
