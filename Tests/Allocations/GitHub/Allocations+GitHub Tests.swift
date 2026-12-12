#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import GitHub
    import Testing

    extension Allocations {
        @Test
        func `GitHub webhook signatures counted by hand`() {
            let body: [UInt8] = Array("{\"zen\":\"Design for failure.\"}".utf8)
            let secret = "a webhook secret"
            let signature = GitHub.Webhook.Signature(of: body, secret: secret)
            let header = signature.text
            Self.record("GitHub.Webhook.Signature.init(of:secret:)", expected: 14) {
                Benchmark.consume(GitHub.Webhook.Signature(of: body, secret: secret))
            }
            Self.record("GitHub.Webhook.Signature.verifies(_:body:secret:)", expected: 13) {
                Benchmark.consume(GitHub.Webhook.Signature.verifies(header, body: body, secret: secret))
            }
            Self.record("GitHub.Webhook.Signature.verifies(_:secret:)", expected: 13) {
                Benchmark.consume(signature.verifies(body, secret: secret))
            }
            Self.record("GitHub.Webhook.Signature.init(_:)", expected: 0) {
                Benchmark.consume(GitHub.Webhook.Signature(header))
            }
        }
    }
#endif
