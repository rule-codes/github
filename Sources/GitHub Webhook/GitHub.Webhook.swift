import GitHub
import JSON

extension GitHub.Webhook {
    static func json(_ body: [UInt8]) -> JSON? {
        do throws(JSON.Error) {
            return try JSON.parse(String(decoding: body, as: UTF8.self))
        } catch {
            return nil
        }
    }

    static func repository(_ json: JSON) -> GitHub.Repository.Slug? {
        let name = String(json["repository"]["full_name"])
        let parts = name.split(separator: "/", omittingEmptySubsequences: false)
        guard parts.count == 2, parts.allSatisfy(segment), parts[1] != ".", parts[1] != ".." else { return nil }
        return GitHub.Repository.Slug(name)
    }

    static func segment(_ text: Substring) -> Bool {
        !text.isEmpty
            && text.utf8.allSatisfy { byte in
                (byte >= 0x30 && byte <= 0x39) || ((byte | 0x20) >= 0x61 && (byte | 0x20) <= 0x7A) || byte == 0x2D || byte == 0x2E
                    || byte == 0x5F
            }
    }
}
