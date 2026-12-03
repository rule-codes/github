#if HTTPClient
    import Byte
    public import GitHub_Workflows
    public import HTTP
    public import HTTP_Client
    import JSON
    import RFC_3986
    import RFC_9110
    import Tagged

    extension GitHub.Repository.Workflow.Dispatch.Client {
        public init(http: HTTP.Client, token: String) {
            self.init {
                (
                    request: GitHub.Repository.Workflow.Dispatch.Request
                ) async throws(Either<Async.Lifecycle.Error, GitHub.Repository.Workflow.Dispatch.Error>) in
                let message: IETF.RFC.`9110`.Message.Request<[Byte]>
                do throws(GitHub.Repository.Workflow.Dispatch.Error) {
                    message = try Self.message(request, token: token)
                } catch {
                    throw .right(error)
                }

                let response: IETF.RFC.`9110`.Message.Response<[Byte]>
                do throws(HTTP.Client.Error) {
                    response = try await http.send(message)
                } catch {
                    guard !Task<Never, Never>.isCancelled else { throw .left(.cancelled) }
                    throw .right(.transport)
                }

                do throws(GitHub.Repository.Workflow.Dispatch.Error) {
                    try Self.outcome(response)
                } catch {
                    throw .right(error)
                }
            }
        }
    }

    extension GitHub.Repository.Workflow.Dispatch.Client {
        static func message(
            _ request: GitHub.Repository.Workflow.Dispatch.Request,
            token: String
        ) throws(GitHub.Repository.Workflow.Dispatch.Error) -> IETF.RFC.`9110`.Message.Request<[Byte]> {
            let owner = request.repository.owner.underlying
            let name = request.repository.name.underlying
            let workflow = request.workflow.description
            guard
                Self.segment(owner, extra: [0x2D]),
                Self.segment(name, extra: [0x2D, 0x2E, 0x5F]),
                Self.segment(workflow, extra: [0x2D, 0x2E, 0x5F]),
                name != ".", name != "..", workflow != ".", workflow != "..",
                !request.ref.isEmpty
            else { throw .transport }

            let address = "https://api.github.com/repos/\(owner)/\(name)/actions/workflows/\(workflow)/dispatches"
            let resource: IETF.RFC.`3986`.URI
            do throws(IETF.RFC.`3986`.Error) {
                resource = try IETF.RFC.`3986`.URI(address)
            } catch {
                throw .transport
            }

            var headers = IETF.RFC.`9110`.Message.Headers()
            do throws(IETF.RFC.`9110`.Field.Error) {
                headers.append(try .init(name: "Accept", value: "application/vnd.github+json"))
                headers.append(try .init(name: "Authorization", value: "Bearer \(token)"))
                headers.append(try .init(name: "Content-Type", value: "application/json"))
                headers.append(try .init(name: "User-Agent", value: "swift-github"))
                headers.append(try .init(name: "X-GitHub-Api-Version", value: "2022-11-28"))
            } catch {
                throw .transport
            }

            return .init(
                method: .post,
                target: .resource(resource),
                headers: headers,
                content: Self.body(request)
            )
        }

        static func body(_ request: GitHub.Repository.Workflow.Dispatch.Request) -> [Byte] {
            var members: [(String, JSON)] = [("ref", .string(request.ref))]
            if !request.inputs.isEmpty {
                let inputs = request.inputs.sorted { $0.key < $1.key }.map { ($0.key, JSON.string($0.value)) }
                members.append(("inputs", .object(inputs)))
            }
            return JSON.object(members).serialize(as: [UInt8].self).map { Byte($0) }
        }

        /// Whether `text` is one non-empty path segment of ASCII letters, digits and the bytes in `extra`.
        static func segment(_ text: String, extra: Set<UInt8>) -> Bool {
            !text.isEmpty
                && text.utf8.allSatisfy { byte in
                    (byte >= 0x30 && byte <= 0x39) || ((byte | 0x20) >= 0x61 && (byte | 0x20) <= 0x7A)
                        || extra.contains(byte)
                }
        }

        static func outcome(
            _ response: IETF.RFC.`9110`.Message.Response<[Byte]>
        ) throws(GitHub.Repository.Workflow.Dispatch.Error) {
            guard response.status.isSuccessful else {
                switch response.status.code {
                case 401: throw .authentication
                case 403: throw .forbidden
                case 404: throw .notFound
                case 422: throw .unprocessable
                default: throw .rejected
                }
            }
        }
    }
#endif
