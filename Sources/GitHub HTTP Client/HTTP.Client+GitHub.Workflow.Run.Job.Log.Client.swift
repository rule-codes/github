#if HTTPClient
    import Byte
    public import GitHub
    public import HTTP
    public import HTTP_Client
    import IETF_RFC_9110
    import Tagged

    extension GitHub.Workflow.Run.Job.Log.Client {
        public init(http: HTTP.Client, token: String) {
            self.init { (request: GitHub.Workflow.Run.Job.Log) async throws(Failure) -> String in
                guard
                    let slug = GitHub.Wire.path(request.repository),
                    let message = GitHub.Wire.message(
                        .get,
                        "\(GitHub.Wire.origin)/repos/\(slug)/actions/jobs/\(request.job)/logs",
                        token: token
                    )
                else { throw .right(.transport) }

                let first = try await Self.send(message, over: http)
                guard first.status.code == 301 || first.status.code == 302 else {
                    return try Self.text(first)
                }
                let name = IETF.RFC.`9110`.Field.Name(unchecked: "Location")
                guard
                    let location = first.headers[name].first?.text,
                    location.hasPrefix("https://"),
                    let kept = GitHub.Wire.message(.get, location, token: nil)
                else { throw .right(.malformedResponse) }
                return try Self.text(try await Self.send(kept, over: http))
            }
        }
    }

    extension GitHub.Workflow.Run.Job.Log.Client {
        typealias Failure = Either<Async.Lifecycle.Error, GitHub.Workflow.Run.Job.Log.Error>

        static func send(
            _ message: IETF.RFC.`9110`.Message.Request<[Byte]>,
            over http: HTTP.Client
        ) async throws(Failure) -> IETF.RFC.`9110`.Message.Response<[Byte]> {
            do throws(HTTP.Client.Error) {
                return try await http.send(message)
            } catch {
                guard !Task<Never, Never>.isCancelled else { throw .left(.cancelled) }
                throw .right(.transport)
            }
        }

        static func text(_ response: IETF.RFC.`9110`.Message.Response<[Byte]>) throws(Failure) -> String {
            guard response.status.isSuccessful else {
                switch response.status.code {
                case 401: throw .right(.authentication)
                case 403: throw .right(.forbidden)
                case 404, 410: throw .right(.notFound)
                default: throw .right(.rejected)
                }
            }
            return GitHub.Wire.text(response.content)
        }
    }
#endif
