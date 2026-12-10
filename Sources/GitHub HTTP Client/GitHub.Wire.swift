#if HTTPClient
    import Byte
    import GitHub
    import IETF_RFC_3986
    import IETF_RFC_9110
    import Tagged

    extension GitHub {
        enum Wire {}
    }

    extension GitHub.Wire {
        static let origin = "https://api.github.com"

        static func path(_ repository: GitHub.Repository.Slug) -> String? {
            let owner = repository.owner.underlying
            let name = repository.name.underlying
            guard
                Self.segment(owner, extra: [0x2D]),
                Self.segment(name, extra: [0x2D, 0x2E, 0x5F]),
                name != ".", name != ".."
            else { return nil }
            return "\(owner)/\(name)"
        }

        static func segment(_ text: String, extra: Set<UInt8>) -> Bool {
            !text.isEmpty
                && text.utf8.allSatisfy { byte in
                    (byte >= 0x30 && byte <= 0x39) || ((byte | 0x20) >= 0x61 && (byte | 0x20) <= 0x7A)
                        || extra.contains(byte)
                }
        }

        static func message(
            _ method: IETF.RFC.`9110`.Method,
            _ address: String,
            token: String?,
            content: [Byte]? = nil
        ) -> IETF.RFC.`9110`.Message.Request<[Byte]>? {
            let resource: IETF.RFC.`3986`.URI
            do throws(IETF.RFC.`3986`.Error) {
                resource = try IETF.RFC.`3986`.URI(address)
            } catch {
                return nil
            }
            var headers = IETF.RFC.`9110`.Message.Headers()
            do throws(IETF.RFC.`9110`.Field.Error) {
                if let token {
                    headers.append(try .init(name: "Accept", value: "application/vnd.github+json"))
                    headers.append(try .init(name: "Authorization", value: "Bearer \(token)"))
                    headers.append(try .init(name: "X-GitHub-Api-Version", value: "2022-11-28"))
                }
                if content != nil {
                    headers.append(try .init(name: "Content-Type", value: "application/json"))
                }
                headers.append(try .init(name: "User-Agent", value: "swift-github"))
            } catch {
                return nil
            }
            return .init(method: method, target: .resource(resource), headers: headers, content: content)
        }

        static func text(_ content: [Byte]?) -> String {
            String(decoding: (content ?? []).map(\.bitPattern), as: UTF8.self)
        }
    }
#endif
