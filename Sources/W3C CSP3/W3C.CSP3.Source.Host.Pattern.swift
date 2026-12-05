public import IETF_RFC_3986
import IETF_RFC_791

extension W3C.CSP3.Source.Host {
    /// The host part of a host source: `"*" / [ "*." ] 1*host-char *( "." 1*host-char ) [ "." ]`.
    ///
    /// The host is an RFC 3986 host that the CSP grammar allows: an IPv4 address, or a registered name of labels of
    /// ASCII letters, digits and `-`, separated by `.` and optionally ending in `.`. IPv6 addresses and names with
    /// other characters are refused.
    public struct Pattern: Sendable, Hashable {
        /// The host, or `nil` for `*`, which matches any host.
        public let host: IETF.RFC.`3986`.URI.Host?
        /// What the pattern matches: the host itself, or every subdomain of it (`*.` and the host).
        public let match: Match

        /// The pattern for `host`, or for every subdomain of `host`. Throws `invalidHost` when the CSP grammar does
        /// not allow the host, or `ipv6Host` for an IPv6 address.
        public init(
            _ host: IETF.RFC.`3986`.URI.Host,
            match: Match = .host
        ) throws(W3C.CSP3.Source.Error) {
            guard host.ipv6Address == nil else { throw .ipv6Host }
            let text = Self.text(of: host)
            guard Self.isHostName(text) else { throw .invalidHost(text) }
            self.host = host
            self.match = match
        }

        init(any _: Void) {
            self.host = nil
            self.match = .host
        }
    }
}

extension W3C.CSP3.Source.Host.Pattern {
    /// `*`: any host.
    public static let any = Self(any: ())

    /// The host part `text` spells: `*`, a host, or `*.` and a host. Registered names are kept in lowercase.
    public init(parsing text: some StringProtocol) throws(W3C.CSP3.Source.Error) {
        let text = String(text)
        if text == "*" {
            self = .any
            return
        }
        let wildcard = text.hasPrefix("*.")
        let name = wildcard ? String(text.dropFirst(2)) : text
        guard Self.isHostName(name) else { throw .invalidHost(text) }
        let host: IETF.RFC.`3986`.URI.Host
        do throws(IETF.RFC.`3986`.URI.Host.Error) {
            host = try IETF.RFC.`3986`.URI.Host(name)
        } catch {
            throw .invalidHost(text)
        }
        try self.init(host, match: wildcard ? .subdomains : .host)
    }

    /// The host part as it is written in a host source.
    public var serialized: String {
        guard let host else { return "*" }
        return switch match {
        case .host: Self.text(of: host)
        case .subdomains: "*." + Self.text(of: host)
        }
    }

    /// The text of an IPv4 address or a registered name. No pattern holds an IPv6 address.
    static func text(of host: IETF.RFC.`3986`.URI.Host) -> String {
        host.ipv4Address?.description ?? host.registeredNameValue ?? ""
    }

    /// `1*host-char *( "." 1*host-char ) [ "." ]`
    static func isHostName(_ text: String) -> Bool {
        var labels = text.split(separator: ".", omittingEmptySubsequences: false)
        if labels.count > 1, labels.last?.isEmpty == true { labels.removeLast() }
        return labels.allSatisfy { label in
            !label.isEmpty
                && label.utf8.allSatisfy {
                    W3C.CSP3.Grammar.isAlpha($0) || W3C.CSP3.Grammar.isDigit($0) || $0 == 0x2D
                }
        }
    }
}
