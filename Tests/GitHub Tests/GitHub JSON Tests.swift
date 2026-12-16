import JSON
import Testing

@testable import GitHub

enum `GitHub JSON Tests` {
    static func fixture<Coder: JSON.Coding>(_ text: String, _ coder: Coder) throws(JSON.Error) -> Coder.Output {
        let value = try coder.parse(text)
        var written: [UInt8] = []
        try coder.serialize(value, into: &written)
        #expect(String(decoding: written, as: UTF8.self) == text)
        return value
    }

    static let time = "2026-12-01T10:20:30Z"

    static func account(_ type: String) -> String {
        #"{"login":"coenttb","id":1,"node_id":"U_1","avatar_url":"https://avatars.githubusercontent.com/u/1","gravatar_id":"","#
            + #""url":"https://api.github.com/users/coenttb","html_url":"https://github.com/coenttb","type":""# + type
            + #"","site_admin":false}"#
    }

    static let user = account("User")

    static let sample = #"{"timestamp":"2026-12-01T10:20:30Z","count":3,"uniques":2}"#
}

extension `GitHub JSON Tests` {
    @Suite("`GitHub JSON Tests`.Unit")
    struct Unit {
        @Test
        func `owners, users and their licenses keep GitHub's text`() throws {
            let user = try `GitHub JSON Tests`.fixture(`GitHub JSON Tests`.user, GitHub.User.Summary.coder)
            #expect(user.login == .init("coenttb"))
            #expect(user.id == .init(1))
            let owner = try `GitHub JSON Tests`.fixture(
                `GitHub JSON Tests`.account("Organization"),
                GitHub.Owner.Summary.coder
            )
            #expect(owner.type == "Organization")
            let license = try `GitHub JSON Tests`.fixture(
                #"{"key":"apache-2.0","name":"Apache License 2.0","spdx_id":"Apache-2.0","url":null,"node_id":"L_1"}"#,
                GitHub.Repository.License.coder
            )
            #expect(license.url == nil)
            let profile = try `GitHub JSON Tests`.fixture(
                #"{"login":"coenttb","id":1,"name":null,"email":null,"avatar_url":"https://avatars.githubusercontent.com/u/1","bio":null,"#
                    + #""company":null,"blog":"","location":null,"public_repos":1,"public_gists":0,"followers":2,"following":3,"#
                    + #""created_at":"2026-12-01T10:20:30Z","updated_at":"2026-12-01T10:20:30Z"}"#,
                GitHub.User.Profile.coder
            )
            #expect(profile.followers == 2)
            let email = try `GitHub JSON Tests`.fixture(
                #"{"email":"coen@example.com","primary":true,"verified":true,"visibility":null}"#,
                GitHub.User.Email.coder
            )
            #expect(email.primary)
            let stargazer = try `GitHub JSON Tests`.fixture(
                #"{"starred_at":"2026-12-01T10:20:30Z","user":"# + `GitHub JSON Tests`.user + "}",
                GitHub.Repository.Stargazer.coder
            )
            #expect(stargazer.user == user)
        }

        @Test
        func `a repository's metadata keeps GitHub's text`() throws {
            let text =
                #"{"id":5,"node_id":"R_5","name":"github","full_name":"rule-codes/github","owner":"#
                + `GitHub JSON Tests`.account("Organization")
                + #","html_url":"https://github.com/rule-codes/github","url":"https://api.github.com/repos/rule-codes/github","#
                + #""homepage":"https://rule.codes","description":null,"private":false,"fork":false,"archived":false,"disabled":false,"#
                + #""is_template":false,"has_issues":true,"has_projects":true,"has_downloads":true,"has_wiki":false,"has_pages":false,"#
                + #""allow_forking":true,"language":"Swift","visibility":"public","default_branch":"main","topics":["swift"],"#
                + #""license":{"key":"apache-2.0","name":"Apache License 2.0","spdx_id":"Apache-2.0","url":null,"node_id":"L_1"},"#
                + #""stargazers_count":1,"forks_count":0,"open_issues_count":2,"watchers_count":1,"size":10,"#
                + #""created_at":"2026-12-01T10:20:30Z","updated_at":"2026-12-01T10:20:30Z","pushed_at":null,"#
                + #""security_and_analysis":{"secret_scanning":{"status":"enabled"}}}"#
            let metadata = try `GitHub JSON Tests`.fixture(text, GitHub.Repository.Metadata.coder)
            #expect(metadata.slug.description == "rule-codes/github")
            #expect(metadata.security == GitHub.Repository.Security(isScanning: true))
            #expect(metadata.topics == ["swift"])

            let unscanned = String(text.dropLast(#"{"secret_scanning":{"status":"enabled"}}}"#.count)) + #"{"dependabot":{}}}"#
            #expect(try GitHub.Repository.Metadata.coder.parse(unscanned).security == nil)

            let summary = try `GitHub JSON Tests`.fixture(
                #"{"id":5,"name":"github","archived":false,"disabled":false,"fork":false,"visibility":"public"}"#,
                GitHub.Repository.Summary.coder
            )
            #expect(summary.visibility == .public)
        }

        @Test
        func `traffic keeps GitHub's text`() throws {
            let sample = try `GitHub JSON Tests`.fixture(`GitHub JSON Tests`.sample, GitHub.Traffic.Sample.coder)
            #expect(sample.count == 3)
            let views = try `GitHub JSON Tests`.fixture(
                #"{"count":3,"uniques":2,"views":["# + `GitHub JSON Tests`.sample + "]}",
                GitHub.Traffic.Views.coder
            )
            #expect(views.views == [sample])
            let clones = try `GitHub JSON Tests`.fixture(
                #"{"count":3,"uniques":2,"clones":["# + `GitHub JSON Tests`.sample + "]}",
                GitHub.Traffic.Clones.coder
            )
            #expect(clones.clones == [sample])
            let path = try `GitHub JSON Tests`.fixture(
                #"{"path":"/rule-codes/github","title":"github","count":3,"uniques":2}"#,
                GitHub.Traffic.Path.coder
            )
            #expect(path.title == "github")
            let referrer = try `GitHub JSON Tests`.fixture(
                #"{"referrer":"github.com","count":3,"uniques":2}"#,
                GitHub.Traffic.Referrer.coder
            )
            #expect(referrer.referrer == "github.com")
        }

        @Test
        func `branches, commits and contents keep GitHub's text`() throws {
            let head = try `GitHub JSON Tests`.fixture(
                #"{"name":"main","commit":{"sha":"a1","commit":{"tree":{"sha":"t1"}}}}"#,
                GitHub.Branch.Head.coder
            )
            #expect(head.tree == "t1")
            let summary = try `GitHub JSON Tests`.fixture(
                #"{"name":"main","commit":{"sha":"a1"},"protected":true}"#,
                GitHub.Branch.Summary.coder
            )
            #expect(summary.protected)
            #expect(try GitHub.Branch.Summary.coder.parse(#"{"name":"main","commit":{"sha":"a1"}}"#).protected == false)
            let comparison = try `GitHub JSON Tests`.fixture(#"{"ahead_by":1,"behind_by":2}"#, GitHub.Branch.Comparison.coder)
            #expect(comparison.behind == 2)
            let commit = try `GitHub JSON Tests`.fixture(#"{"sha":"a1","parents":[{"sha":"b1"}]}"#, GitHub.Commit.coder)
            #expect(commit.parents == ["b1"])
            #expect(try `GitHub JSON Tests`.fixture("[]", GitHub.Repository.Entry.coder) == .directory)
            #expect(try `GitHub JSON Tests`.fixture(#"{"type":"symlink"}"#, GitHub.Repository.Entry.coder) == .symbolicLink)
            let reporting = try `GitHub JSON Tests`.fixture(#"{"enabled":true}"#, GitHub.Repository.Reporting.coder)
            #expect(reporting.isEnabled)
            let rulesets = try `GitHub JSON Tests`.fixture(
                #"[{"id":7,"name":"main","target":"branch","enforcement":"active"}]"#,
                GitHub.Items<GitHub.Ruleset>.coder
            )
            #expect(rulesets.items.map(\.id) == [7])
            let rule = try `GitHub JSON Tests`.fixture(#"{"type":"pull_request","ruleset_id":7}"#, GitHub.Ruleset.Rule.coder)
            #expect(rule.ruleset == 7)
        }

        @Test
        func `issues and messages keep GitHub's text`() throws {
            #expect(try `GitHub JSON Tests`.fixture(#"{"state":"closed"}"#, GitHub.Issue.Change.coder).state == .closed)
            #expect(try `GitHub JSON Tests`.fixture(#"{"title":"t","body":"b"}"#, GitHub.Issue.Draft.coder).labels.isEmpty)
            #expect(try `GitHub JSON Tests`.fixture(#"{"title":"t","body":"b","labels":["x"]}"#, GitHub.Issue.Draft.coder).labels == ["x"])
            #expect(try `GitHub JSON Tests`.fixture(#"{"body":"b"}"#, GitHub.Issue.Note.coder).body == "b")
            let summary = try `GitHub JSON Tests`.fixture(
                #"{"number":1,"node_id":"I_1","title":"t","state":"open"}"#,
                GitHub.Issue.Summary.coder
            )
            #expect(summary.nodeID == "I_1")
            let entry = try `GitHub JSON Tests`.fixture(
                #"{"id":1,"body":"b","user":{"login":"coenttb"},"author_association":"OWNER","performed_via_github_app":null,"#
                    + #""created_at":"2026-12-01T10:20:30Z","html_url":"https://github.com/rule-codes/github/issues/1#issuecomment-1"}"#,
                GitHub.Issue.Comments.Entry.coder
            )
            #expect(entry.app == nil)
            #expect(entry.author == .init("coenttb"))
            let message = try `GitHub JSON Tests`.fixture(
                #"{"message":"Not Found","documentation_url":"https://docs.github.com/rest"}"#,
                GitHub.Message.coder
            )
            #expect(message.type == nil)
        }

        @Test
        func `workflows keep GitHub's text`() throws {
            let job = try `GitHub JSON Tests`.fixture(
                #"{"id":5,"name":"build","created_at":"2026-12-01T10:20:30Z","started_at":null,"completed_at":null,"#
                    + #""conclusion":"success","runner_name":null}"#,
                GitHub.Workflow.Run.Job.coder
            )
            #expect(job.conclusion == .success)
            #expect(job.started == nil)
            let unknown = try GitHub.Workflow.Run.Job.coder.parse(#"{"name":"build","started_at":"","conclusion":"stale"}"#)
            #expect(unknown.conclusion == nil)
            #expect(unknown.started == nil)
            let run = try `GitHub JSON Tests`.fixture(
                #"{"id":9,"status":"in_progress","conclusion":null,"head_sha":"c0ffee1","workflow_id":7,"event":"push"}"#,
                GitHub.Workflow.Run.Summary.coder
            )
            #expect(run.status == .inProgress)
            #expect(try `GitHub JSON Tests`.fixture(#"{"ref":"main"}"#, GitHub.Workflow.Trigger.coder).inputs.isEmpty)
            let trigger = try `GitHub JSON Tests`.fixture(#"{"ref":"main","inputs":{"a":"1","b":"2"}}"#, GitHub.Workflow.Trigger.coder)
            #expect(trigger.inputs == ["a": "1", "b": "2"])
            #expect(throws: JSON.Error.self) { try GitHub.Workflow.Trigger.coder.parse(#"{"ref":""}"#) }
        }

        @Test
        func `the GraphQL calls and OAuth keep GitHub's text`() throws {
            let item = try `GitHub JSON Tests`.fixture(
                #"{"data":{"addProjectV2ItemById":{"item":{"id":"PVTI_1"}}}}"#,
                GitHub.Project.Item.coder
            )
            #expect(item.id == "PVTI_1")
            let add = GitHub.Project.Addition(project: "P_1", content: "I_1")
            var written: [UInt8] = []
            try GitHub.Project.Addition.coder.serialize(add, into: &written)
            #expect(try GitHub.Project.Addition.coder.parse(String(decoding: written, as: UTF8.self)) == add)

            let page = try `GitHub JSON Tests`.fixture(
                #"{"data":{"repositoryOwner":{"__typename":"Organization","repositories":{"totalCount":2,"#
                    + #""pageInfo":{"hasNextPage":true,"endCursor":"c1"},"nodes":[{"name":"github","visibility":"PUBLIC","#
                    + #""isArchived":false,"isEmpty":false,"description":null}]}}}}"#,
                GitHub.Owner.Repositories.Page.coder
            )
            #expect(page.kind == .organization)
            #expect(page.next == "c1")
            #expect(page.entries.map(\.visibility) == [.public])
            let none = try `GitHub JSON Tests`.fixture(#"{"data":{"repositoryOwner":null}}"#, GitHub.Owner.Repositories.Page.coder)
            #expect(none.kind == nil)
            #expect(throws: JSON.Error.self) {
                try GitHub.Owner.Repositories.Page.coder.parse(#"{"data":null,"errors":[{"message":"no"}]}"#)
            }

            let repositories = GitHub.Owner.Repositories(owner: "rule-codes", public: true, after: "c1")
            var request: [UInt8] = []
            try GitHub.Owner.Repositories.coder.serialize(repositories, into: &request)
            #expect(try GitHub.Owner.Repositories.coder.parse(String(decoding: request, as: UTF8.self)) == repositories)

            let token = try `GitHub JSON Tests`.fixture(
                #"{"access_token":"gho_1","token_type":"bearer","scope":"repo"}"#,
                GitHub.OAuth.Token.coder
            )
            #expect(token.value == "gho_1")
            let exchange = try `GitHub JSON Tests`.fixture(
                #"{"client_id":"c","client_secret":"s","code":"x","redirect_uri":"https://rule.codes/callback"}"#,
                GitHub.OAuth.Exchange.coder
            )
            #expect(exchange.redirect != nil)
            #expect(try `GitHub JSON Tests`.fixture(#"{"client_id":"c","client_secret":"s","code":"x"}"#, GitHub.OAuth.Exchange.coder).redirect == nil)
        }
    }
}
