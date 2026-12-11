public import IETF_RFC_3986

extension GitHub.Repository {
    // UNFROZEN: a GitHub API record; more of its fields may be read.
    public struct License: Equatable, Hashable, Sendable {
        public let key: String
        public let name: String
        public let spdx: String
        public let url: IETF.RFC.`3986`.URI?
        public let node: String

        public init(
            key: String,
            name: String,
            spdx: String,
            url: IETF.RFC.`3986`.URI?,
            node: String
        ) {
            self.key = key
            self.name = name
            self.spdx = spdx
            self.url = url
            self.node = node
        }
    }
}
