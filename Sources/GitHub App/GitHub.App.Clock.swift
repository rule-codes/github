#if App
    public import GitHub
    private import Kernel_Core

    #if !os(Windows)
        private import ISO_9945_Kernel_Time
    #endif

    extension GitHub.App {

        @frozen public enum Clock {}
    }

    extension GitHub.App.Clock {
        public static func now() -> Swift.Int64 {
            Time.Instant.realtime().seconds
        }
    }
#endif
