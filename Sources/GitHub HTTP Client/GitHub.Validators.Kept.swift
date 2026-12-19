#if HTTPClient
    import Byte
    import Cardinal
    import GitHub
    import HTTP
    import HTTP_Client
    import IETF_RFC_9110
    import Synchronization

    extension GitHub.Validators {

        struct Kept: Swift.Sendable {
            let tag: IETF.RFC.`9110`.Field.Value
            let answer: IETF.RFC.`9110`.Message.Response<[Byte]>
        }
    }
#endif
