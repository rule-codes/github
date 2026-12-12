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
            Self.record("GitHub.App.Token.serialize(_:)", expected: 1) {
                Benchmark.consume(GitHub.App.Token.serialize(token))
            }
        }
    }
#endif
