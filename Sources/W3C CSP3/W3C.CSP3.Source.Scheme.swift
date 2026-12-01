extension W3C.CSP3.Source {
    /// A URL scheme, `ALPHA *( ALPHA / DIGIT / "+" / "-" / "." )`, kept in ASCII lowercase.
    public struct Scheme: Sendable, Hashable {
        public let name: String

        /// The scheme `name` spells, without the colon.
        public init(_ name: String) throws(W3C.CSP3.Source.Error) {
            let units = Array(name.utf8)
            guard let first = units.first, W3C.CSP3.Grammar.isAlpha(first),
                units.allSatisfy({
                    W3C.CSP3.Grammar.isAlpha($0) || W3C.CSP3.Grammar.isDigit($0)
                        || $0 == 0x2B || $0 == 0x2D || $0 == 0x2E
                })
            else { throw .invalidScheme(name) }
            self.name = W3C.CSP3.Grammar.lowercased(name)
        }

        init(unchecked name: String) {
            self.name = name
        }
    }
}

extension W3C.CSP3.Source.Scheme {
    public static let http = Self(unchecked: "http")
    public static let https = Self(unchecked: "https")
    public static let ws = Self(unchecked: "ws")
    public static let wss = Self(unchecked: "wss")
    public static let data = Self(unchecked: "data")
    public static let blob = Self(unchecked: "blob")
}

extension W3C.CSP3.Source.Scheme {
    /// The scheme source: the name and a colon, such as `https:`.
    public var serialized: String { "\(name):" }
}
