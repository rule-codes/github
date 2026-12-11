#if App
    public import GitHub

    extension GitHub.App {
        public enum Variable: Sendable {}
    }

    extension GitHub.App.Variable {
        public static let identity = "GITHUB_APP_ID"

        public static let key = "GITHUB_APP_PRIVATE_KEY_PATH"
    }
#endif
