#if CLI
    internal import Byte
    internal import Either
    internal import File_System
    public import GitHub
    public import HTTP
    public import HTTP_Router
    public import HTTP_Router_Interface
    public import IETF_RFC_9110
    internal import Process
    internal import Thread

    extension GitHub.CLI: HTTP.Transport {
        public typealias Chunks = HTTP.Sending<Never>.Whole

        public func send(_ request: HTTP.Router.Request) async throws(Error) -> HTTP.Router.Response {
            guard var target = request.target.reference else {
                throw .malformed("gh api takes a path, not \(request.target)")
            }
            if target.first == "/" { target.removeFirst() }
            var arguments = ["gh", "api", "-i", "--method", "\(request.method)"]
            for field in request.headers {
                arguments += ["-H", "\(field.name): \(field.value.text)"]
            }
            var staged: File.Path? = nil
            if let content = request.content, !content.isEmpty {
                let path = try Self.stage(content)
                staged = path
                arguments += ["--input", path.description]
            }
            arguments.append(target)
            defer {
                if let staged {
                    do throws(File.System.Delete.Error) {
                        try File.System.Delete.delete(at: staged)
                    } catch {}
                }
            }
            let output: Process.Output
            do throws(Either<Thread.Pool.Error, Process.Error>) {
                output = try await Thread.Pool.shared.run { () throws(Process.Error) in
                    try Process.Spawn.run(
                        .init(executable: "/usr/bin/env", arguments: arguments, stdout: .pipe, stderr: .pipe)
                    )
                }
            } catch {
                throw .spawn("cannot run gh: \(error)")
            }
            guard case .exited(let code) = output.status else {
                throw .exit("gh did not exit normally: \(output.status)")
            }
            let stdout = output.stdout ?? []
            guard !stdout.isEmpty else {
                let message = Swift.String(decoding: output.stderr ?? [], as: Swift.UTF8.self)
                throw .exit(
                    "gh api \("\(request.method)") \(target) exited \(code) and wrote no response"
                        + (message.isEmpty ? "" : ": \(message)")
                )
            }
            return try Self.response(stdout)
        }

        public func stream(_ request: HTTP.Router.Request) async throws(Error) -> HTTP.Message.Response<Chunks> {
            let response = try await send(request)
            return .init(
                status: response.status,
                reason: response.reason,
                headers: response.headers,
                content: .init(response.content),
                trailers: response.trailers
            )
        }
    }

    extension GitHub.CLI {
        private static func stage(_ body: [Byte]) throws(Error) -> File.Path {
            let anchor: File.Path
            do throws(File.Path.Error) {
                anchor = try File.Path.Temporary.deterministic(prefix: "github-cli-body", key: "", suffix: "")
            } catch {
                throw .body("cannot resolve a temporary directory: \(error)")
            }
            let path: File.Path
            do throws(File.Path.Temporary.Error) {
                path = try File.Path.Temporary.sibling(of: anchor, prefix: "github-cli-body-", suffix: ".json")
            } catch {
                throw .body("cannot mint a temporary body path: \(error)")
            }
            do throws(File.System.Write.Atomic.Error) {
                try File(path).write.atomic(contentsOf: body)
            } catch {
                throw .body("cannot stage the request body: \(error)")
            }
            return path
        }

        public static func response(_ bytes: [UInt8]) throws(Error) -> HTTP.Router.Response {
            var lines: [[UInt8]] = []
            var current: [UInt8] = []
            var index = bytes.startIndex
            var body: [Byte] = []
            var headed = false
            while index < bytes.endIndex {
                let byte = bytes[index]
                index += 1
                guard byte == 0x0A else {
                    current.append(byte)
                    continue
                }
                if current.last == 0x0D { current.removeLast() }
                if current.isEmpty, !lines.isEmpty {
                    headed = true
                    break
                }
                lines.append(current)
                current.removeAll(keepingCapacity: true)
            }
            if headed {
                body = bytes[index...].map { Byte($0) }
            } else if !current.isEmpty {
                if current.last == 0x0D { current.removeLast() }
                lines.append(current)
            }
            guard let first = lines.first, !first.isEmpty else {
                throw .malformed("gh wrote no status line")
            }
            let line = Swift.String(decoding: first, as: Swift.UTF8.self)
            let fields = line.split(separator: " ", omittingEmptySubsequences: true)
            guard fields.count >= 2, let code = Swift.Int(fields[1]) else {
                throw .malformed("cannot read a status code from \(line)")
            }
            var headers = HTTP.Message.Headers()
            for bytes in lines.dropFirst() {
                let text = Swift.String(decoding: bytes, as: Swift.UTF8.self)
                guard let separator = text.firstIndex(of: ":") else {
                    throw .malformed("cannot read a header field from \(text)")
                }
                var value = text[text.index(after: separator)...]
                while value.first == " " || value.first == "\t" { value = value.dropFirst() }
                do throws(HTTP.Field.Error) {
                    headers.append(try .init(name: Swift.String(text[..<separator]), value: Swift.String(value)))
                } catch {
                    throw .malformed("cannot read a header field from \(text): \(error)")
                }
            }
            return .init(status: .init(code), headers: headers, content: body)
        }
    }
#endif
