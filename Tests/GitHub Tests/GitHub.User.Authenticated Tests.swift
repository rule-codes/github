import Email
import IETF_RFC_3339
import IETF_RFC_3986
import IETF_RFC_6531
import Tagged
import Testing

@testable import GitHub

enum `GitHub.User.Authenticated Tests` {
    typealias Authenticated = GitHub.User.Authenticated
    typealias Failure = GitHub.User.Fixture.Failure
}

extension `GitHub.User.Authenticated Tests` {
    @Suite("`GitHub.User.Authenticated Tests`.Unit")
    struct Unit {
        @Test
        func `Profile preserves typed provider values and nullable email`() throws(IETF.RFC.`3339`.DateTime.Error) {
            let created = try IETF.RFC.`3339`.DateTime("2020-01-01T00:00:00Z")
            let updated = try IETF.RFC.`3339`.DateTime("2026-07-22T00:00:00Z")
            let avatar: IETF.RFC.`3986`.URI
            do throws(IETF.RFC.`3986`.Error) {
                avatar = try IETF.RFC.`3986`.URI("https://avatars.githubusercontent.com/u/1")
            } catch {
                Issue.record("invalid RFC 3986 fixture: \(error)")
                return
            }
            let user = GitHub.User.Profile(
                id: .init(1),
                login: .init("octocat"),
                name: "The Octocat",
                email: nil,
                avatar: avatar,
                bio: nil,
                company: "@github",
                blog: "https://github.blog",
                location: "San Francisco",
                repositories: 8,
                gists: 8,
                followers: 100,
                following: 0,
                created: created,
                updated: updated
            )

            #expect(user.email == nil)
            #expect(user.repositories == 8)
        }

        @Test
        func `Email list requires a typed non-null email address`() throws {
            let email = Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("octocat@github.com"))
            let item = GitHub.User.Email(email: email, primary: true, verified: true, visibility: "public")

            #expect(item.email == email)
            #expect(item.verified == true)
        }

        @Test
        func `Authenticated-user lookup preserves its typed failure`() async {
            let client = Authenticated.Client<Failure>(
                profile: { (user: Authenticated) async throws(Failure) -> GitHub.User.Profile in
                    #expect(user.token == "access-token")
                    throw .expected
                },
                emails: { (_: Authenticated) async throws(Failure) -> [GitHub.User.Email] in throw .unexpected }
            )

            await #expect(throws: Failure.expected) {
                try await client.profile(.init(token: "access-token"))
            }
        }

        @Test
        func `Authenticated-user email listing preserves its typed failure`() async {
            let client = Authenticated.Client<Failure>(
                profile: { (_: Authenticated) async throws(Failure) -> GitHub.User.Profile in throw .unexpected },
                emails: { (user: Authenticated) async throws(Failure) -> [GitHub.User.Email] in
                    #expect(user.token == "access-token")
                    throw .expected
                }
            )

            await #expect(throws: Failure.expected) {
                try await client.emails(.init(token: "access-token"))
            }
        }
    }
}
