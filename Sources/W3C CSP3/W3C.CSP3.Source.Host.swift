public import IETF_RFC_3986

extension W3C.CSP3.Source {
    /// A host source: `[ scheme-part "://" ] host-part [ ":" port-part ] [ path-part ]`.
    public struct Host: Sendable, Hashable {
        public let scheme: Scheme?
        public let host: Pattern
        public let port: Port?
        /// The path part: RFC 3986 `path-absolute`. It starts with `/` but not `//`, and holds no `;` or `,`, which
        /// must be percent-encoded.
        public let path: IETF.RFC.`3986`.URI.Path?

        /// A host source of the parts given. Throws `invalidPath` when the path is not absolute, starts with `//`,
        /// or holds a character `path-absolute` does not allow, or `;` or `,`.
        public init(
            _ host: Pattern,
            scheme: Scheme? = nil,
            port: Port? = nil,
            path: IETF.RFC.`3986`.URI.Path? = nil
        ) throws(W3C.CSP3.Source.Error) {
            if let path {
                guard Self.isPathPart(path.description) else { throw .invalidPath(path.description) }
            }
            self.scheme = scheme
            self.host = host
            self.port = port
            self.path = path
        }
    }
}

extension W3C.CSP3.Source.Host {
    public var serialized: String {
        var result = ""
        if let scheme { result += "\(scheme.name)://" }
        result += host.serialized
        if let port { result += ":\(port.serialized)" }
        if let path { result += path.description }
        return result
    }

    /// The host source `text` spells.
    public init(parsing text: some StringProtocol) throws(W3C.CSP3.Source.Error) {
        var rest = Substring(text)
        var scheme: W3C.CSP3.Source.Scheme?
        if let range = rest.firstRange(of: "://") {
            scheme = try W3C.CSP3.Source.Scheme(String(rest[..<range.lowerBound]))
            rest = rest[range.upperBound...]
        }
        let hostEnd = rest.firstIndex(where: { $0 == ":" || $0 == "/" }) ?? rest.endIndex
        let host = try Pattern(parsing: rest[..<hostEnd])
        rest = rest[hostEnd...]
        var port: Port?
        if rest.first == ":" {
            rest = rest.dropFirst()
            let portEnd = rest.firstIndex(of: "/") ?? rest.endIndex
            let portText = rest[..<portEnd]
            if portText == "*" {
                port = .any
            } else if !portText.isEmpty, portText.utf8.allSatisfy(W3C.CSP3.Grammar.isDigit),
                let number = UInt16(portText)
            {
                port = .number(number)
            } else {
                throw .invalidPort(String(text))
            }
            rest = rest[portEnd...]
        }
        var path: IETF.RFC.`3986`.URI.Path?
        if !rest.isEmpty {
            guard Self.isPathPart(rest) else { throw .invalidPath(String(rest)) }
            do throws(IETF.RFC.`3986`.URI.Path.Error) {
                path = try IETF.RFC.`3986`.URI.Path(rest)
            } catch {
                throw .invalidPath(String(rest))
            }
        }
        try self.init(host, scheme: scheme, port: port, path: path)
    }

    /// `path-absolute` from RFC 3986, with `;` and `,` left out: the delimiters of a policy and a header.
    static func isPathPart(_ path: some StringProtocol) -> Bool {
        let units = Array(path.utf8)
        guard units.first == 0x2F, units.dropFirst().first != 0x2F else { return false }
        var index = 0
        while index < units.count {
            let unit = units[index]
            if unit == 0x25 {
                guard index + 2 < units.count,
                    W3C.CSP3.Grammar.isHexDigit(units[index + 1]),
                    W3C.CSP3.Grammar.isHexDigit(units[index + 2])
                else { return false }
                index += 3
                continue
            }
            let allowed =
                W3C.CSP3.Grammar.isAlpha(unit) || W3C.CSP3.Grammar.isDigit(unit)
                || "-._~!$&'()*+=:@/".utf8.contains(unit)
            guard allowed else { return false }
            index += 1
        }
        return true
    }
}
