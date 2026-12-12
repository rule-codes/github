#if HTTPClient
    import Byte
    public import GitHub
    public import HTTP
    public import HTTP_Client
    import IETF_RFC_9110

    extension GitHub.Workflow.Run.Job.Log.Client {
        public init(http: HTTP.Client, token: String) {
            let github = GitHub.API.legacy(http, token: token)
            typealias Failure = Either<Async.Lifecycle.Error, GitHub.Workflow.Run.Job.Log.Error>
            self.init { (request: GitHub.Workflow.Run.Job.Log) async throws(Failure) -> String in
                guard let github else { throw .right(.transport) }
                let answer: GitHub.Workflow.Run.Job.Log.Answer
                do throws(GitHub.Failure) {
                    answer = try await github.workflows.log(request.repository, job: request.job)
                } catch {
                    throw error.log
                }
                switch answer {
                case .text(let text):
                    return text

                case .moved(let location):
                    var headers = IETF.RFC.`9110`.Message.Headers()
                    headers.append(IETF.RFC.`9110`.Field(name: .init(unchecked: "User-Agent"), value: .init(unchecked: "swift-github")))
                    let response: IETF.RFC.`9110`.Message.Response<[Byte]>
                    do throws(HTTP.Client.Error) {
                        response = try await http.send(.init(method: .get, target: .resource(location), headers: headers))
                    } catch {
                        guard !Task<Never, Never>.isCancelled else { throw .left(.cancelled) }
                        throw .right(.transport)
                    }
                    guard response.status.isSuccessful else {
                        switch response.status.code {
                        case 401: throw .right(.authentication)
                        case 403: throw .right(.forbidden)
                        case 404, 410: throw .right(.notFound)
                        default: throw .right(.rejected)
                        }
                    }
                    return String(decoding: (response.content ?? []).map(\.bitPattern), as: UTF8.self)
                }
            }
        }
    }
#endif
