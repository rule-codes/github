extension GitHub.Workflow.Run.Job.Log {
    /// What a failed job's log says first, and up to fifteen of its error lines: compiler errors and failed tests.
    public struct Failure: Hashable, Sendable {
        public let text: String
        public let excerpt: [String]

        public init?(log: String) {
            var excerpt: [String] = []
            var text: String?
            for raw in log.split(separator: "\n", omittingEmptySubsequences: true) {
                let line = Self.plain(raw)
                guard let reported = Self.reported(line) else { continue }
                if text == nil { text = reported }
                if excerpt.count < 15, !excerpt.contains(line) { excerpt.append(String(line.prefix(300))) }
            }
            guard let text else { return nil }
            self.text = text
            self.excerpt = excerpt
        }
    }
}

extension GitHub.Workflow.Run.Job.Log.Failure {
    static func reported(_ line: String) -> String? {
        let trimmed = line.drop { $0 == " " || $0 == "\t" }
        guard !trimmed.hasPrefix("|"), !trimmed.hasPrefix("`-") else { return nil }
        if let range = line.firstRange(of: " recorded an issue at "), let quote = line[..<range.lowerBound].firstIndex(of: "\"") {
            let issue = line[range.upperBound...]
            return "Test \(line[quote..<range.lowerBound]): \(issue.firstRange(of: ": ").map { issue[$0.upperBound...] } ?? issue)"
        }
        guard let range = line.firstRange(of: "error: ") else { return nil }
        let stops = ["Build failed", "fatalError", "failed with a nonzero exit code", "Process completed with exit code"]
        guard !stops.contains(where: { line.contains($0) }) else { return nil }
        return String(line[range.upperBound...])
    }

    /// A log line without its timestamp and its terminal escapes.
    static func plain(_ raw: Substring) -> String {
        var line = raw.hasSuffix("\r") ? raw.dropLast() : raw
        if line.first?.isNumber == true, let space = line.firstIndex(of: " "), line[..<space].contains("T"), line[..<space].hasSuffix("Z") {
            line = line[line.index(after: space)...]
        }
        var plain = ""
        var escaping = false
        for character in line {
            if escaping {
                if character.isLetter { escaping = false }
            } else if character == "\u{1B}" {
                escaping = true
            } else {
                plain.append(character)
            }
        }
        return plain
    }
}
