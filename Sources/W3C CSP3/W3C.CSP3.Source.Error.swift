extension W3C.CSP3.Source {
    public enum Error: Swift.Error, Sendable, Equatable {
        case empty
        case unknownKeyword(String)
        case invalidScheme(String)
        case invalidHost(String)
        case ipv6Host
        case invalidPort(String)
        case invalidPath(String)
        case invalidNonce(String)
        case invalidHash(String)
    }
}
