#if HTTPClient
    public import GitHub
    public import HTTP
    public import HTTP_Client
    public import IETF_RFC_3986
    public import IETF_RFC_9110

    extension GitHub {
        public static func client(
            token: String,
            agent: String,
            version: GitHub.Version,
            over client: HTTP.Client
        ) throws(IETF.RFC.`9110`.Field.Error) -> HTTP.Client {
            let agent = IETF.RFC.`9110`.Field(name: .init(unchecked: "User-Agent"), value: try .init(agent))
            let api =
                try client
                .origin(IETF.RFC.`3986`.URI(unchecked: "https://api.github.com"))
                .bearer(token)
                .header(IETF.RFC.`9110`.Field(name: .init(unchecked: "Accept"), value: try .init("application/vnd.github+json")))
                .header(IETF.RFC.`9110`.Field(name: GitHub.Version.field, value: try .init(version.description)))
                .header(agent)
            let web =
                client
                .origin(IETF.RFC.`3986`.URI(unchecked: "https://github.com"))
                .header(agent)
            return HTTP.Client { request throws(HTTP.Client.Error) in
                guard request.target.reference?.hasPrefix("/login/oauth/") == true else { return try await api.send(request) }
                return try await web.send(request)
            }
        }
    }
#endif
