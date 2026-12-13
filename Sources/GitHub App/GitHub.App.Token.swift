#if App
    public import GitHub

    extension GitHub.App {

        // UNFROZEN: a GitHub API record; more of its fields may be read.
        public struct Token: Sendable, Equatable {

            public let value: Swift.String

            public let expires: Swift.Int64

            public init(value: Swift.String, expires: Swift.Int64) {
                self.value = value
                self.expires = expires
            }
        }
    }

    extension GitHub.App.Token {

        public static let margin: Swift.Int64 = 300

        public func isUsable(at now: Swift.Int64) -> Swift.Bool {
            expires - now > Self.margin
        }
    }
#endif
