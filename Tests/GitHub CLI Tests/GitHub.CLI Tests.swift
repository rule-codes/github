#if CLI
    import Byte
    import GitHub_CLI
    import HTTP
    import HTTP_Router
    import IETF_RFC_9110
    import Testing

    extension GitHub.CLI {
        @Suite
        struct Test {
            @Suite
            struct Unit {}
        }
    }

    extension GitHub.CLI.Test.Unit {
        static func bytes(_ text: String) -> [UInt8] { Array(text.utf8) }

        static func text(_ bytes: [Byte]?) -> String {
            String(decoding: (bytes ?? []).map(\.underlying), as: UTF8.self)
        }

        @Test
        func `the status, the header fields and the body are read from gh's output`() throws {
            let response = try GitHub.CLI.response(
                Self.bytes("HTTP/2.0 200 OK\r\nContent-Type: application/json\r\nLink:  <x>; rel=\"next\"\r\n\r\n{\"a\":1}\n{\"b\":2}")
            )

            #expect(response.status.code == 200)
            #expect(response.headers[.init(unchecked: "Content-Type")].first?.text == "application/json")
            #expect(response.headers[.init(unchecked: "Link")].first?.text == "<x>; rel=\"next\"")
            #expect(Self.text(response.content) == "{\"a\":1}\n{\"b\":2}")
        }

        @Test
        func `a refusal is an answer with its status, not an error`() throws {
            let response = try GitHub.CLI.response(Self.bytes("HTTP/2.0 404 Not Found\nX: y\n\n{\"message\":\"Not Found\"}"))

            #expect(response.status.code == 404)
            #expect(Self.text(response.content) == "{\"message\":\"Not Found\"}")
        }

        @Test
        func `output without a status code is malformed`() {
            #expect(throws: GitHub.CLI.Error.self) { try GitHub.CLI.response(Self.bytes("nothing\n\n")) }
            #expect(throws: GitHub.CLI.Error.self) { try GitHub.CLI.response([]) }
        }
    }
#endif
