extension W3C.CSP3 {
    /// A source expression, one item of a source list.
    public enum Source: Sendable, Hashable {
        /// A keyword such as `'self'` or `'unsafe-inline'`.
        case keyword(Keyword)
        /// A scheme source such as `https:`.
        case scheme(Scheme)
        /// A host source such as `https://*.example.com:443/path`.
        case host(Host)
        /// A nonce source such as `'nonce-abc123'`.
        case nonce(Nonce)
        /// A hash source such as `'sha256-…'`.
        case hash(Hash)
    }
}

extension W3C.CSP3.Source {
    public static let none: Self = .keyword(.none)
    public static let `self`: Self = .keyword(.`self`)
    public static let unsafeInline: Self = .keyword(.unsafeInline)
    public static let unsafeEval: Self = .keyword(.unsafeEval)
    public static let strictDynamic: Self = .keyword(.strictDynamic)
    public static let unsafeHashes: Self = .keyword(.unsafeHashes)
    public static let reportSample: Self = .keyword(.reportSample)
    public static let unsafeAllowRedirects: Self = .keyword(.unsafeAllowRedirects)
    public static let wasmUnsafeEval: Self = .keyword(.wasmUnsafeEval)
    public static let trustedTypesEval: Self = .keyword(.trustedTypesEval)
    public static let reportSha256: Self = .keyword(.reportSha256)
    public static let reportSha384: Self = .keyword(.reportSha384)
    public static let reportSha512: Self = .keyword(.reportSha512)
    public static let unsafeWebtransportHashes: Self = .keyword(.unsafeWebtransportHashes)
    public static let inlineSpeculationRules: Self = .keyword(.inlineSpeculationRules)

    /// The scheme source for `scheme`, such as `https:`.
    public static func scheme(_ scheme: String) throws(Error) -> Self {
        .scheme(try Scheme(scheme))
    }

    /// The host source `text` spells, such as `*.example.com` or `https://example.com:8443/path`.
    public static func host(_ text: String) throws(Error) -> Self {
        .host(try Host(parsing: text))
    }

    /// The nonce source for a base64 value.
    public static func nonce(_ value: String) throws(Error) -> Self {
        .nonce(try Nonce(value))
    }

    /// The hash source for the digest of `content`'s UTF-8 bytes.
    public static func hash(_ algorithm: Hash.Algorithm, of content: String) -> Self {
        .hash(Hash(algorithm, of: content))
    }

    /// The hash source for the digest of `bytes`.
    public static func hash(_ algorithm: Hash.Algorithm, of bytes: [Byte]) -> Self {
        .hash(Hash(algorithm, of: bytes))
    }
}

extension W3C.CSP3.Source {
    /// The source expression as it is written in a source list.
    public var serialized: String {
        switch self {
        case .keyword(let keyword): keyword.serialized
        case .scheme(let scheme): scheme.serialized
        case .host(let host): host.serialized
        case .nonce(let nonce): nonce.serialized
        case .hash(let hash): hash.serialized
        }
    }

    /// Parses one source expression. Keywords, `'nonce-` and hash algorithms match in any letter case.
    public init(parsing text: some StringProtocol) throws(Error) {
        let text = String(text)
        guard !text.isEmpty else { throw .empty }
        let units = Array(text.utf8)
        self =
            if units.first == 0x27 {
                if let keyword = Keyword(parsing: text) {
                    .keyword(keyword)
                } else if W3C.CSP3.Grammar.hasPrefixIgnoringCase(text, "'nonce-") {
                    .nonce(try Nonce(parsing: text))
                } else {
                    .hash(try Hash(parsing: text))
                }
            } else if units.last == 0x3A {
                .scheme(try Scheme(String(text.dropLast())))
            } else {
                .host(try Host(parsing: text))
            }
    }
}

extension W3C.CSP3.Source: CustomStringConvertible {
    public var description: String { serialized }
}
