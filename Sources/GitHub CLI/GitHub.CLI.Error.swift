#if CLI
    public import GitHub

    extension GitHub.CLI {
        public enum Error: Swift.Error, Sendable, Equatable, CustomStringConvertible {
            case spawn(Swift.String)
            case exit(Swift.String)
            case malformed(Swift.String)
            case body(Swift.String)
        }
    }

    extension GitHub.CLI.Error {
        public var description: Swift.String {
            switch self {
            case .spawn(let message), .exit(let message), .malformed(let message), .body(let message): message
            }
        }
    }
#endif
