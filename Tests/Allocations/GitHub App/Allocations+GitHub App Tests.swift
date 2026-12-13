#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import GitHub
    import GitHub_App
    import JSON
    import Testing

    extension Allocations {
        @Test
        func `GitHub App calls counted by hand`() {
            Self.record("GitHub.App.Permission.init(argument:)", expected: 0) {
                do throws(GitHub.App.Error) {
                    Benchmark.consume(try GitHub.App.Permission(argument: "contents=read"))
                } catch {}
            }
            let token = GitHub.App.Token(value: "a", expires: 1)
            Self.record("GitHub.App.Token.Coder.serialize(_:into:)", expected: 1) {
                var bytes: [UInt8] = []
                bytes.reserveCapacity(1024)
                do throws(JSON.Error) {
                    try GitHub.App.Token.coder.serialize(token, into: &bytes)
                } catch {}
                Benchmark.consume(bytes)
            }
        }
    }
#endif
