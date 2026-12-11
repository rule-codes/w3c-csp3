extension W3C.CSP3.Source {
    public enum Keyword: String, Sendable, Hashable, CaseIterable {
        case none = "none"
        case `self` = "self"
        case unsafeInline = "unsafe-inline"
        case unsafeEval = "unsafe-eval"
        case strictDynamic = "strict-dynamic"
        case unsafeHashes = "unsafe-hashes"
        case reportSample = "report-sample"
        case unsafeAllowRedirects = "unsafe-allow-redirects"
        case wasmUnsafeEval = "wasm-unsafe-eval"
        case trustedTypesEval = "trusted-types-eval"
        case reportSha256 = "report-sha256"
        case reportSha384 = "report-sha384"
        case reportSha512 = "report-sha512"
        case unsafeWebtransportHashes = "unsafe-webtransport-hashes"
        case inlineSpeculationRules = "inline-speculation-rules"
    }
}

extension W3C.CSP3.Source.Keyword {
    public var serialized: String { "'\(rawValue)'" }

    public init?(parsing text: some StringProtocol) {
        let units = Array(text.utf8)
        guard units.count >= 2, units.first == 0x27, units.last == 0x27 else { return nil }
        let inner = String(decoding: units.dropFirst().dropLast(), as: UTF8.self)
        self.init(rawValue: W3C.CSP3.Grammar.lowercased(inner))
    }
}
