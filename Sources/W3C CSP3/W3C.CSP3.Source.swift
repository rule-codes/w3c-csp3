extension W3C.CSP3 {
    public enum Source: Sendable, Hashable {
        case keyword(Keyword)
        case scheme(Scheme)
        case host(Host)
        case nonce(Nonce)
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

    public static func scheme(_ scheme: String) throws(Error) -> Self {
        .scheme(try Scheme(scheme))
    }

    public static func host(_ text: String) throws(Error) -> Self {
        .host(try Host(parsing: text))
    }

    public static func nonce(_ value: String) throws(Error) -> Self {
        .nonce(try Nonce(value))
    }

    public static func hash(_ algorithm: Hash.Algorithm, of content: String) -> Self {
        .hash(Hash(algorithm, of: content))
    }

    public static func hash(_ algorithm: Hash.Algorithm, of bytes: [Byte]) -> Self {
        .hash(Hash(algorithm, of: bytes))
    }
}

extension W3C.CSP3.Source {
    public var serialized: String {
        switch self {
        case .keyword(let keyword): keyword.serialized
        case .scheme(let scheme): scheme.serialized
        case .host(let host): host.serialized
        case .nonce(let nonce): nonce.serialized
        case .hash(let hash): hash.serialized
        }
    }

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
