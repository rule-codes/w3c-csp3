extension W3C.CSP3.Source {
    public struct Nonce: Sendable, Hashable {
        public let value: String

        public init(_ value: String) throws(W3C.CSP3.Source.Error) {
            guard W3C.CSP3.Grammar.isBase64Value(value) else { throw .invalidNonce(value) }
            self.value = value
        }
    }
}

extension W3C.CSP3.Source.Nonce {
    public var serialized: String { "'nonce-\(value)'" }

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
