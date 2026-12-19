#if HTTPClient
    import Byte
    import Cardinal
    import GitHub
    import HTTP
    import HTTP_Client
    import IETF_RFC_9110
    import Synchronization

    extension GitHub.Validators {
        struct Key: Swift.Hashable, Swift.Sendable {
            let target: IETF.RFC.`9110`.Target
            let headers: IETF.RFC.`9110`.Message.Headers
        }
    }
#endif
