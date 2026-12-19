#if HTTPClient
    public import Byte
    public import Cardinal
    public import GitHub
    public import HTTP
    public import HTTP_Client
    public import IETF_RFC_9110
    import Synchronization

    extension GitHub {
        public final class Validators: Swift.Sendable {
            let limit: Cardinal
            // swift-linter:disable:next lock without reason
            // REASON: the store is read and written from the synchronous parts of many concurrent
            // sends; an actor would add a hop to every GitHub call, and no atomic holds a dictionary.
            let kept: Mutex<[Key: Kept]>

            public init(limit: Cardinal = 4096) {
                self.limit = limit
                self.kept = Mutex([:])
            }
        }
    }

    extension GitHub.Validators {
        public var count: Cardinal {
            Cardinal(Swift.UInt(kept.withLock { $0.count }))
        }

        public func revalidating(_ client: HTTP.Client) -> HTTP.Client {
            HTTP.Client { [self] request throws(HTTP.Client.Error) in
                guard request.method == .get else { return try await client.send(request) }
                let key = Key(target: request.target, headers: request.headers)
                let before = kept.withLock { $0[key] }
                var conditional = request
                if let before {
                    conditional.headers.remove(.ifNoneMatch)
                    conditional.headers.append(IETF.RFC.`9110`.Field(name: .ifNoneMatch, value: before.tag))
                }
                let response = try await client.send(conditional)
                if response.status == .notModified, let before { return before.answer }
                if response.status == .ok, let tag = response.headers[.etag].first {
                    let limit = Swift.Int(clamping: limit.rawValue)
                    kept.withLock { kept in
                        if kept[key] == nil, kept.count >= limit { kept.removeAll(keepingCapacity: true) }
                        kept[key] = Kept(tag: tag, answer: response)
                    }
                }
                return response
            }
        }
    }
#endif
