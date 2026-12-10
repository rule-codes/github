#if HTTPClient
    import Byte
    import GitHub_HTTP_Client
    import HTTP
    import HTTP_Client
    import IETF_RFC_3339
    import IETF_RFC_9110
    import Tagged
    import Testing

    extension GitHub.Workflow.Run.Jobs.Client {
        @Suite
        struct Transport {
            @Suite struct Unit {}
        }
    }

    extension GitHub.Workflow.Run.Jobs.Client.Transport.Unit {
        typealias Client = GitHub.Workflow.Run.Jobs.Client

        static let request = GitHub.Workflow.Run.Jobs(
            repository: .init(owner: "acme", name: "fleet"),
            run: GitHub.Workflow.Run.ID(47)
        )

        static func response(_ body: String, link: String? = nil) throws -> IETF.RFC.`9110`.Message.Response<[Byte]> {
            var headers = IETF.RFC.`9110`.Message.Headers()
            if let link { headers.append(try .init(name: "Link", value: link)) }
            return .init(status: .ok, headers: headers, content: body.utf8.map { Byte($0) })
        }

        @Test
        func `the request is a GET of the run's jobs on api.github.com with the bearer token`() async throws {
            let authorization = try IETF.RFC.`9110`.Field(name: "Authorization", value: "Bearer secret")
            let answer = try Self.response(#"{"total_count": 0, "jobs": []}"#)
            let http = HTTP.Client.answered { request in
                #expect(request.method == .get)
                #expect(
                    request.target.reference
                        == "https://api.github.com/repos/acme/fleet/actions/runs/47/jobs?per_page=100&page=1"
                )
                #expect(request.headers.contains(authorization))
                return answer
            }
            _ = try await Client(http: http, token: "secret").page(Self.request)
        }

        @Test
        func `a page decodes each job's id, times, conclusion and runner, and follows the next link`() async throws {
            let answer = try Self.response(
                #"""
                {"total_count": 2, "jobs": [
                  {"id": 9001, "name": "sweep / Part (linux-1)", "created_at": "2026-01-02T03:01:00Z", "started_at": "2026-01-02T03:02:00Z",
                   "completed_at": "2026-01-02T03:30:00Z", "conclusion": "timed_out", "runner_name": "GitHub Actions 7"},
                  {"name": "sweep / Record", "created_at": "2026-01-02T03:31:00Z", "started_at": null,
                   "completed_at": null, "conclusion": null, "runner_name": null}
                ]}
                """#,
                link: #"<https://api.github.com/repositories/1/actions/runs/47/jobs?per_page=100&page=2>; rel="next""#
            )
            let http = HTTP.Client.answered { _ in answer }
            let page = try await Client(http: http, token: "secret").page(Self.request)
            #expect(page.elements.map(\.name) == ["sweep / Part (linux-1)", "sweep / Record"])
            #expect(page.elements.map(\.id) == [9001, nil])
            #expect(page.elements[0].started?.description == "2026-01-02T03:02:00Z")
            #expect(page.elements[0].conclusion == .timedOut)
            #expect(page.elements[0].runner == "GitHub Actions 7")
            #expect(page.elements[1].started == nil)
            #expect(page.elements[1].conclusion == nil)
            #expect(page.next?.page.rawValue == 2)
        }
    }
#endif
