import Byte
import GitHub
import HTTP
import HTTP_Router
import HTTP_Router_Interface
import IETF_RFC_9110
import Interface
import JSON
import Testing

extension GitHub.API.Test.Unit {
    @Test
    func `a commit, a branch's rules, the rulesets and vulnerability reporting are read under the repository`() throws {
        #expect(try printed(.repositories(.commit(Self.slug, reference: "abc123"))).target.reference == "/repos/rule-codes/github/commits/abc123")
        #expect(try printed(.repositories(.rules(Self.slug, branch: "main"))).target.reference == "/repos/rule-codes/github/rules/branches/main")
        #expect(
            try printed(.repositories(.rulesets(Self.slug, parents: true))).target.reference
                == "/repos/rule-codes/github/rulesets?includes_parents=true"
        )
        #expect(
            try printed(.repositories(.reporting(Self.slug))).target.reference
                == "/repos/rule-codes/github/private-vulnerability-reporting"
        )
    }
}

extension GitHub.API.Test.Integration {
    static let settings: @Sendable (HTTP.Router.Request) async -> HTTP.Router.Response = { request in
        switch request.target.reference {
        case "/repos/rule-codes/github/commits/abc":
            response(.ok, #"{"sha":"abc","parents":[{"sha":"p1","url":"u"},{"sha":"p2"}]}"#)

        case "/repos/rule-codes/github/rules/branches/main":
            response(.ok, #"[{"type":"deletion","ruleset_id":7},{"type":"non_fast_forward","ruleset_id":7,"parameters":{}}]"#)

        case "/repos/rule-codes/github/rulesets?includes_parents=true":
            response(.ok, #"[{"id":7,"name":"main","target":"branch","enforcement":"active"},{"id":8,"name":"tags","target":"tag","enforcement":"evaluate"}]"#)

        case "/repos/rule-codes/github/private-vulnerability-reporting":
            response(.ok, #"{"enabled":true}"#)

        default:
            response(.notFound, #"{"message":"Not Found","documentation_url":"https://docs.github.com"}"#)
        }
    }

    @Test
    func `a commit names its parents and a branch's rules and the rulesets are read as lists`() async throws {
        let github = GitHub.API(sending: Self.settings)

        #expect(try await github.repositories.commit(Self.slug, reference: "abc") == GitHub.Commit(sha: "abc", parents: ["p1", "p2"]))
        #expect(try await github.repositories.rules(Self.slug, branch: "main").items.map(\.type) == ["deletion", "non_fast_forward"])
        #expect(
            try await github.repositories.rulesets(Self.slug, parents: true).items
                == [
                    GitHub.Ruleset(id: 7, name: "main", target: "branch", enforcement: "active"),
                    GitHub.Ruleset(id: 8, name: "tags", target: "tag", enforcement: "evaluate"),
                ]
        )
        #expect(try await github.repositories.reporting(Self.slug) == GitHub.Repository.Reporting(isEnabled: true))
    }

    @Test
    func `a repository's secret scanning is read where GitHub shows it`() throws {
        let coder = GitHub.Repository.Security.coder

        #expect(try coder.parse(#"{"secret_scanning":{"status":"enabled"}}"#) == GitHub.Repository.Security(isScanning: true))
        var written: [UInt8] = []
        try coder.serialize(.init(isScanning: false), into: &written)
        #expect(String(decoding: written, as: UTF8.self) == #"{"secret_scanning":{"status":"disabled"}}"#)
        #expect(try coder.parse(String(decoding: written, as: UTF8.self)) == GitHub.Repository.Security(isScanning: false))
    }
}
