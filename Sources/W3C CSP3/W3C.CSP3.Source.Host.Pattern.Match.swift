extension W3C.CSP3.Source.Host.Pattern {
    /// What a host pattern matches.
    public enum Match: Sendable, Hashable {
        /// The host itself, such as `example.com`.
        case host
        /// Every subdomain of the host, not the host itself, such as `*.example.com`.
        case subdomains
    }
}
