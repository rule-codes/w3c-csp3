extension W3C.CSP3.Source {
    public enum Error: Swift.Error, Sendable, Equatable {
        case empty
        /// A quoted expression that is no keyword, nonce or hash the package knows.
        case unknownKeyword(String)
        case invalidScheme(String)
        case invalidHost(String)
        /// An IPv6 address, which the CSP host grammar does not allow.
        case ipv6Host
        case invalidPort(String)
        case invalidPath(String)
        case invalidNonce(String)
        case invalidHash(String)
    }
}
