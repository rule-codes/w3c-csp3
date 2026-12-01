extension W3C.CSP3.Directive {
    /// A directive name: `1*( ALPHA / DIGIT / "-" )`, kept in ASCII lowercase.
    public struct Name: Sendable, Hashable, RawRepresentable {
        public let rawValue: String

        /// The name `rawValue` spells, in lowercase, or `nil` when it is empty or holds a character other than an
        /// ASCII letter, digit or `-`.
        public init?(rawValue: String) {
            guard !rawValue.isEmpty,
                rawValue.utf8.allSatisfy({
                    W3C.CSP3.Grammar.isAlpha($0) || W3C.CSP3.Grammar.isDigit($0) || $0 == 0x2D
                })
            else { return nil }
            self.rawValue = W3C.CSP3.Grammar.lowercased(rawValue)
        }

        init(unchecked rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension W3C.CSP3.Directive.Name: CustomStringConvertible {
    public var description: String { self.rawValue }
}

extension W3C.CSP3.Directive.Name {
    public static let childSrc = Self(unchecked: "child-src")
    public static let connectSrc = Self(unchecked: "connect-src")
    public static let defaultSrc = Self(unchecked: "default-src")
    public static let fontSrc = Self(unchecked: "font-src")
    public static let frameSrc = Self(unchecked: "frame-src")
    public static let imgSrc = Self(unchecked: "img-src")
    public static let manifestSrc = Self(unchecked: "manifest-src")
    public static let mediaSrc = Self(unchecked: "media-src")
    public static let objectSrc = Self(unchecked: "object-src")
    public static let scriptSrc = Self(unchecked: "script-src")
    public static let scriptSrcElem = Self(unchecked: "script-src-elem")
    public static let scriptSrcAttr = Self(unchecked: "script-src-attr")
    public static let styleSrc = Self(unchecked: "style-src")
    public static let styleSrcElem = Self(unchecked: "style-src-elem")
    public static let styleSrcAttr = Self(unchecked: "style-src-attr")
    public static let workerSrc = Self(unchecked: "worker-src")

    public static let webrtc = Self(unchecked: "webrtc")

    public static let baseURI = Self(unchecked: "base-uri")
    public static let sandbox = Self(unchecked: "sandbox")

    public static let formAction = Self(unchecked: "form-action")
    public static let frameAncestors = Self(unchecked: "frame-ancestors")

    public static let reportURI = Self(unchecked: "report-uri")
    public static let reportTo = Self(unchecked: "report-to")

    public static let upgradeInsecureRequests = Self(unchecked: "upgrade-insecure-requests")
    public static let requireTrustedTypesFor = Self(unchecked: "require-trusted-types-for")
    public static let trustedTypes = Self(unchecked: "trusted-types")
}
