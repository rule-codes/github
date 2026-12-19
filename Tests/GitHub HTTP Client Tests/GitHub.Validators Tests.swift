#if HTTPClient
    import Byte
    import Cardinal
    import GitHub_HTTP_Client
    import HTTP
    import HTTP_Client
    import IETF_RFC_9110
    import Synchronization
    import Testing

    extension GitHub.Validators {
        @Suite(.timeLimit(.minutes(1)))
        struct Revalidating {}
    }

    extension GitHub.Validators.Revalidating {
        final class Sent: Swift.Sendable {
            let tags = Mutex<[Swift.String?]>([])
        }

        @Test
        func `a second identical read sends If-None-Match and gives back the kept answer on 304`() async throws {
            let sent = Sent()
            let http = HTTP.Client.answered { request in
                let tag = request.headers[.ifNoneMatch].first?.text
                sent.tags.withLock { $0.append(tag) }
                guard tag == nil else { return .init(status: .notModified, content: nil) }
                return .init(
                    status: .ok,
                    headers: [IETF.RFC.`9110`.Field(name: .etag, value: .init(unchecked: "\"a1\""))],
                    content: [Byte](utf8: "[1]")
                )
            }
            let validators = GitHub.Validators()
            let client = validators.revalidating(http)
            let request = IETF.RFC.`9110`.Message.Request<[Byte]>(method: .get, target: .init(unchecked: "/repos/o/r/commits/main/check-runs"))

            let first = try await client.send(request)
            let second = try await client.send(request)

            #expect(sent.tags.withLock { $0 } == [nil, "\"a1\""])
            #expect(first.status == .ok)
            #expect(second.status == .ok)
            #expect(second.content == [Byte](utf8: "[1]"))
            #expect(validators.count == 1 as Cardinal)
        }

        @Test
        func `a write is sent as it is and keeps nothing`() async throws {
            let sent = Sent()
            let http = HTTP.Client.answered { request in
                sent.tags.withLock { $0.append(request.headers[.ifNoneMatch].first?.text) }
                return .init(status: .ok, headers: [IETF.RFC.`9110`.Field(name: .etag, value: .init(unchecked: "\"b\""))], content: nil)
            }
            let validators = GitHub.Validators()
            let client = validators.revalidating(http)
            let request = IETF.RFC.`9110`.Message.Request<[Byte]>(method: .post, target: .init(unchecked: "/repos/o/r/issues/1/comments"))

            _ = try await client.send(request)
            _ = try await client.send(request)

            #expect(sent.tags.withLock { $0 } == [nil, nil])
            #expect(validators.count == 0 as Cardinal)
        }
    }
#endif
