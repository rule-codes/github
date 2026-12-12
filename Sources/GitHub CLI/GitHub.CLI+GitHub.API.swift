#if CLI
    public import GitHub
    internal import HTTP_Router_Interface

    extension GitHub.CLI {
        public var api: GitHub.API { GitHub.API(over: self) }
    }
#endif
