import RFC_3339
import Tagged
import Testing

@testable import GitHub

enum `GitHub.Traffic Tests` {
    typealias Client = GitHub.Traffic.Client
    typealias Clones = GitHub.Traffic.Clones
    typealias Failure = GitHub.Traffic.Fixture.Failure
    typealias Views = GitHub.Traffic.Views
}

extension `GitHub.Traffic Tests` {
    @Suite("`GitHub.Traffic Tests`.Unit")
    struct Unit {
        @Test
        func `Traffic preserves RFC 3339 timestamps and nonnegative wire counts`() throws(IETF.RFC.`3339`.DateTime.Error) {
            let timestamp = try IETF.RFC.`3339`.DateTime("2026-07-22T10:00:00Z")
            let sample = GitHub.Traffic.Sample(timestamp: timestamp, count: 12, uniques: 7)
            let views = Views(count: 12, uniques: 7, views: [sample])

            #expect(views.views.first?.timestamp == timestamp)
            #expect(views.count == UInt64(12))
            #expect(views.uniques == UInt64(7))
        }

        @Test
        func `Traffic and Stargazers remain distinct provider domains`() {
            #expect(String(reflecting: Views.self).contains("Traffic"))
            #expect(String(reflecting: GitHub.Repository.Stargazers.self).contains("Stargazers"))
        }

        @Test
        func `Each traffic endpoint is a typed one-call capability`() async throws(Failure) {
            let client = Client<Failure>(
                views: { slug, interval async throws(Failure) in
                    #expect(slug.description == "swiftlang/swift")
                    #expect(interval == .day)
                    return .init(count: 1, uniques: 1, views: [])
                },
                clones: { _, interval async throws(Failure) in
                    #expect(interval == .week)
                    return .init(count: 2, uniques: 2, clones: [])
                },
                paths: { _ async throws(Failure) in [] },
                referrers: { _ async throws(Failure) in [] }
            )
            let slug = GitHub.Repository.Slug(owner: .init("swiftlang"), name: .init("swift"))

            #expect(try await client.views(slug, .day).count == 1)
            #expect(try await client.clones(slug, .week).count == 2)
            #expect(try await client.paths(slug).isEmpty)
            #expect(try await client.referrers(slug).isEmpty)
        }

        @Test
        func `Traffic endpoint failures remain typed`() async {
            let client = Client<Failure>(
                views: { (_, _) async throws(Failure) -> Views in throw .expected },
                clones: { (_, _) async throws(Failure) -> Clones in throw .expected },
                paths: { (_) async throws(Failure) -> [GitHub.Traffic.Path] in throw .expected },
                referrers: { (_) async throws(Failure) -> [GitHub.Traffic.Referrer] in throw .expected }
            )
            let slug = GitHub.Repository.Slug(owner: .init("swiftlang"), name: .init("swift"))

            await #expect(throws: Failure.expected) { try await client.views(slug, nil) }
            await #expect(throws: Failure.expected) { try await client.clones(slug, nil) }
            await #expect(throws: Failure.expected) { try await client.paths(slug) }
            await #expect(throws: Failure.expected) { try await client.referrers(slug) }
        }
    }
}
