#if App
    public import File_System
    public import GitHub

    extension GitHub.App {

        @frozen public enum Key: Sendable, Equatable {

            case file(File)

            case keychain(service: Swift.String)
        }
    }

    extension GitHub.App.Key {

        func pem() throws(GitHub.App.Error) -> Swift.String {
            switch self {
            case .file(let file):
                guard file.stat.exists else {
                    throw .key("the configured signing key \(file.path) does not exist")
                }
                return try GitHub.App.read(file)

            case .keychain(let service):
                return try GitHub.App.Keychain.secret(service: service)
            }
        }
    }
#endif
