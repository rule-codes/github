import IETF_RFC_3986
import Testing

@testable import GitHub

enum `GitHub.OAuth.Exchange Tests` {
    typealias Exchange = GitHub.OAuth.Exchange
    typealias Fixture = GitHub.OAuth.Fixture
    typealias Token = GitHub.OAuth.Token
}

extension `GitHub.OAuth.Exchange Tests` {
    @Suite("`GitHub.OAuth.Exchange Tests`.Unit")
    struct Unit {
        @Test
        func `Token exchange preserves provider wire values`() throws(IETF.RFC.`3986`.Error) {
            let redirect = try IETF.RFC.`3986`.URI("https://example.com/oauth/callback")
            let exchange = Exchange(
                client: "client-id",
                secret: "client-secret",
                code: "authorization-code",
                redirect: redirect
            )
            let token = Token(value: "access-token", type: "bearer", scope: "read:user,user:email")

            #expect(exchange.redirect == redirect)
            #expect(token.type == "bearer")
            #expect(token.scope == "read:user,user:email")
        }

        @Test
        func `Token exchange preserves its typed failure`() async {
            let client = Exchange.Client<Fixture.Failure> {
                (exchange: Exchange) async throws(Fixture.Failure) in
                #expect(exchange.code == "code")
                throw .expected
            }
            let exchange = Exchange(client: "client-id", secret: "client-secret", code: "code")

            await #expect(throws: Fixture.Failure.expected) {
                try await client.exchange(exchange)
            }
        }
    }
}
