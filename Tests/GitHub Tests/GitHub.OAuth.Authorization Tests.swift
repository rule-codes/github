import IETF_RFC_3986
import Testing

@testable import GitHub

enum `GitHub.OAuth.Authorization Tests` {
    typealias Authorization = GitHub.OAuth.Authorization
    typealias Fixture = GitHub.OAuth.Fixture
}

extension `GitHub.OAuth.Authorization Tests` {
    @Suite("`GitHub.OAuth.Authorization Tests`.Unit")
    struct Unit {
        @Test
        func `Authorization preserves provider query values`() throws(IETF.RFC.`3986`.Error) {
            let redirect = try IETF.RFC.`3986`.URI("https://example.com/oauth/callback")
            let authorization = Authorization(
                client: "client-id",
                redirect: redirect,
                scopes: ["read:user", "user:email"],
                state: "opaque-state"
            )

            #expect(authorization.redirect == redirect)
            #expect(authorization.scopes == ["read:user", "user:email"])
        }

        @Test
        func `Authorization preserves its typed failure`() throws(IETF.RFC.`3986`.Error) {
            let client = Authorization.Client<Fixture.Failure> {
                (authorization: Authorization) throws(Fixture.Failure) in
                #expect(authorization.client == "client-id")
                throw .expected
            }
            let authorization = Authorization(
                client: "client-id",
                redirect: try IETF.RFC.`3986`.URI("https://example.com/callback"),
                scopes: ["read:user"],
                state: "state"
            )

            #expect(throws: Fixture.Failure.expected) {
                try client.authorize(authorization)
            }
        }
    }
}
