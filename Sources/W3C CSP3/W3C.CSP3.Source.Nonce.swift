extension W3C.CSP3.Source {
    /// A nonce source: `'nonce-` base64-value `'`.
    public struct Nonce: Sendable, Hashable {
        /// The base64 value, as given.
        public let value: String

        /// The nonce for `value`, which must be a `base64-value`: base64 or base64url characters, then at most two
        /// `=`.
        public init(_ value: String) throws(W3C.CSP3.Source.Error) {
            guard W3C.CSP3.Grammar.isBase64Value(value) else { throw .invalidNonce(value) }
            self.value = value
        }
    }
}

extension W3C.CSP3.Source.Nonce {
    public var serialized: String { "'nonce-\(value)'" }

    /// The nonce source `text` spells with its quotes. The `nonce-` prefix matches in any letter case.
    public init(parsing text: some StringProtocol) throws(W3C.CSP3.Source.Error) {
        let units = Array(text.utf8)
        guard units.count > 8, W3C.CSP3.Grammar.hasPrefixIgnoringCase(text, "'nonce-"), units.last == 0x27 else {
            throw .invalidNonce(String(text))
        }
        let value = String(decoding: units.dropFirst(7).dropLast(), as: UTF8.self)
        guard W3C.CSP3.Grammar.isBase64Value(value) else { throw .invalidNonce(String(text)) }
        self.value = value
    }
}
