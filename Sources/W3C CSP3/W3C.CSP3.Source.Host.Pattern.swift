public import IETF_RFC_3986
import IETF_RFC_791

extension W3C.CSP3.Source.Host {
    public struct Pattern: Sendable, Hashable {
        public let host: IETF.RFC.`3986`.URI.Host?
        public let match: Match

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
    public static let any = Self(any: ())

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

    public var serialized: String {
        guard let host else { return "*" }
        return switch match {
        case .host: Self.text(of: host)
        case .subdomains: "*." + Self.text(of: host)
        }
    }

    static func text(of host: IETF.RFC.`3986`.URI.Host) -> String {
        host.ipv4Address?.description ?? host.registeredNameValue ?? ""
    }

    static func isHostName(_ text: String) -> Bool {
        var units = text.utf8[...]
        if units.count > 1, units.last == 0x2E { units = units.dropLast() }
        var previous: UInt8 = 0x2E
        for unit in units {
            if unit == 0x2E {
                guard previous != 0x2E else { return false }
            } else {
                guard W3C.CSP3.Grammar.isAlpha(unit) || W3C.CSP3.Grammar.isDigit(unit) || unit == 0x2D else {
                    return false
                }
            }
            previous = unit
        }
        return previous != 0x2E
    }
}
