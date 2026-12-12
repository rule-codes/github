#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import GitHub
    import HTTP
    import HTTP_Router
    import JSON
    import Testing

    extension Allocations {
        @Test
        func `GitHub routes counted by hand`() {
            Self.record("GitHub.Branches.Compare.route", expected: 9) { Benchmark.consume(GitHub.Branches.Compare.route) }
            Self.record("GitHub.Branches.Delete.route", expected: 14) { Benchmark.consume(GitHub.Branches.Delete.route) }
            Self.record("GitHub.Branches.Head.route", expected: 14) { Benchmark.consume(GitHub.Branches.Head.route) }
            Self.record("GitHub.Branches.List.route", expected: 9) { Benchmark.consume(GitHub.Branches.List.route) }
            Self.record("GitHub.Issues.Comment.route", expected: 19) { Benchmark.consume(GitHub.Issues.Comment.route) }
            Self.record("GitHub.Issues.Comments.route", expected: 9) { Benchmark.consume(GitHub.Issues.Comments.route) }
            Self.record("GitHub.Issues.Open.route", expected: 14) { Benchmark.consume(GitHub.Issues.Open.route) }
            Self.record("GitHub.Issues.Update.route", expected: 16) { Benchmark.consume(GitHub.Issues.Update.route) }
            Self.record("GitHub.OAuth.API.Exchange.route", expected: 11) { Benchmark.consume(GitHub.OAuth.API.Exchange.route) }
            Self.record("GitHub.Organizations.Repositories.route", expected: 6) { Benchmark.consume(GitHub.Organizations.Repositories.route) }
            Self.record("GitHub.Projects.Add.route", expected: 9) { Benchmark.consume(GitHub.Projects.Add.route) }
            Self.record("GitHub.Repositories.Clones.route", expected: 14) { Benchmark.consume(GitHub.Repositories.Clones.route) }
            Self.record("GitHub.Repositories.Content.route", expected: 14) { Benchmark.consume(GitHub.Repositories.Content.route) }
            Self.record("GitHub.Repositories.Metadata.route", expected: 9) { Benchmark.consume(GitHub.Repositories.Metadata.route) }
            Self.record("GitHub.Repositories.Paths.route", expected: 12) { Benchmark.consume(GitHub.Repositories.Paths.route) }
            Self.record("GitHub.Repositories.Referrers.route", expected: 12) { Benchmark.consume(GitHub.Repositories.Referrers.route) }
            Self.record("GitHub.Repositories.Stargazers.route", expected: 11) { Benchmark.consume(GitHub.Repositories.Stargazers.route) }
            Self.record("GitHub.Repositories.Views.route", expected: 14) { Benchmark.consume(GitHub.Repositories.Views.route) }
            Self.record("GitHub.User.API.Emails.route", expected: 7) { Benchmark.consume(GitHub.User.API.Emails.route) }
            Self.record("GitHub.User.API.Profile.route", expected: 7) { Benchmark.consume(GitHub.User.API.Profile.route) }
            Self.record("GitHub.User.API.Repositories.route", expected: 6) { Benchmark.consume(GitHub.User.API.Repositories.route) }
            Self.record("GitHub.Webhook.Deliver.route", expected: 12) { Benchmark.consume(GitHub.Webhook.Deliver.route) }
            Self.record("GitHub.Workflows.Dispatch.route", expected: 19) { Benchmark.consume(GitHub.Workflows.Dispatch.route) }
            Self.record("GitHub.Workflows.Jobs.route", expected: 9) { Benchmark.consume(GitHub.Workflows.Jobs.route) }
            Self.record("GitHub.Workflows.Log.route", expected: 17) { Benchmark.consume(GitHub.Workflows.Log.route) }
            Self.record("GitHub.Workflows.Summary.route", expected: 14) { Benchmark.consume(GitHub.Workflows.Summary.route) }
        }

        @Test
        func `GitHub JSON values counted by hand`() {
            let comparison = GitHub.Branch.Comparison(ahead: 1, behind: 1)
            Self.record("GitHub.Branch.Comparison.serialize(_:)", expected: 1) { Benchmark.consume(GitHub.Branch.Comparison.serialize(comparison)) }
            let change = GitHub.Issue.Change(state: .open)
            Self.record("GitHub.Issue.Change.serialize(_:)", expected: 1) { Benchmark.consume(GitHub.Issue.Change.serialize(change)) }
            let draft = GitHub.Issue.Draft(title: "a", body: "a")
            Self.record("GitHub.Issue.Draft.serialize(_:)", expected: 1) { Benchmark.consume(GitHub.Issue.Draft.serialize(draft)) }
            let note = GitHub.Issue.Note(body: "a")
            Self.record("GitHub.Issue.Note.serialize(_:)", expected: 1) { Benchmark.consume(GitHub.Issue.Note.serialize(note)) }
            let summary = GitHub.Issue.Summary(number: 1, nodeID: "a", title: "a", state: .open)
            Self.record("GitHub.Issue.Summary.serialize(_:)", expected: 1) { Benchmark.consume(GitHub.Issue.Summary.serialize(summary)) }
            let message = GitHub.Message(message: "a")
            Self.record("GitHub.Message.serialize(_:)", expected: 1) { Benchmark.consume(GitHub.Message.serialize(message)) }
            let exchange = GitHub.OAuth.Exchange(client: "a", secret: "a", code: "a")
            Self.record("GitHub.OAuth.Exchange.serialize(_:)", expected: 1) { Benchmark.consume(GitHub.OAuth.Exchange.serialize(exchange)) }
            let token = GitHub.OAuth.Token(value: "a", type: "a", scope: "a")
            Self.record("GitHub.OAuth.Token.serialize(_:)", expected: 1) { Benchmark.consume(GitHub.OAuth.Token.serialize(token)) }
            let addItem = GitHub.Project.AddItem(projectNodeID: "a", contentNodeID: "a")
            Self.record("GitHub.Project.AddItem.serialize(_:)", expected: 2) { Benchmark.consume(GitHub.Project.AddItem.serialize(addItem)) }
            let item = GitHub.Project.Item(id: "a")
            Self.record("GitHub.Project.Item.serialize(_:)", expected: 4) { Benchmark.consume(GitHub.Project.Item.serialize(item)) }
            let referrer = GitHub.Traffic.Referrer(referrer: "a", count: 1, uniques: 1)
            Self.record("GitHub.Traffic.Referrer.serialize(_:)", expected: 1) { Benchmark.consume(GitHub.Traffic.Referrer.serialize(referrer)) }
            let job = GitHub.Workflow.Run.Job(name: "a")
            Self.record("GitHub.Workflow.Run.Job.serialize(_:)", expected: 2) { Benchmark.consume(GitHub.Workflow.Run.Job.serialize(job)) }
            let trigger = GitHub.Workflow.Trigger(ref: "a")
            Self.record("GitHub.Workflow.Trigger.serialize(_:)", expected: 1) { Benchmark.consume(GitHub.Workflow.Trigger.serialize(trigger)) }
        }
    }
#endif
