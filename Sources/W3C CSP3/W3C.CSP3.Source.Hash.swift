import FIPS_180_4
import IETF_RFC_4648

extension W3C.CSP3.Source {
    /// A hash source: `'` hash-algorithm `-` base64-value `'`.
    public struct Hash: Sendable, Hashable {
        public let algorithm: Algorithm
        /// The base64 value of the digest, as given.
        public let value: String

        /// The hash source for a base64 value that is already computed. The value must be a `base64-value`.
        public init(_ algorithm: Algorithm, base64 value: String) throws(W3C.CSP3.Source.Error) {
            guard W3C.CSP3.Grammar.isBase64Value(value) else { throw .invalidHash(value) }
            self.algorithm = algorithm
            self.value = value
        }

        /// The hash source for `bytes`: the padded base64 of their digest under `algorithm`.
        public init(_ algorithm: Algorithm, of bytes: [Byte]) {
            self.algorithm = algorithm
            self.value = String.base64(algorithm.digest(bytes).bytes)
        }

        /// The hash source for the UTF-8 bytes of `content`, such as the text of an inline `<script>` or `<style>`
        /// element.
        public init(_ algorithm: Algorithm, of content: String) {
            self.init(algorithm, of: [Byte](utf8: content))
        }
    }
}

extension W3C.CSP3.Source.Hash {
    public var serialized: String { "'\(algorithm.name)-\(value)'" }

    /// The hash source `text` spells with its quotes. The algorithm matches in any letter case.
    public init(parsing text: some StringProtocol) throws(W3C.CSP3.Source.Error) {
        let units = Array(text.utf8)
        guard units.count >= 2, units.first == 0x27, units.last == 0x27 else { throw .invalidHash(String(text)) }
        let inner = units.dropFirst().dropLast()
        guard let dash = inner.firstIndex(of: 0x2D) else { throw .unknownKeyword(String(text)) }
        let name = W3C.CSP3.Grammar.lowercased(String(decoding: inner[..<dash], as: UTF8.self))
        guard let algorithm = Algorithm(name: name) else { throw .unknownKeyword(String(text)) }
        let value = String(decoding: inner[(dash + 1)...], as: UTF8.self)
        guard W3C.CSP3.Grammar.isBase64Value(value) else { throw .invalidHash(String(text)) }
        self.algorithm = algorithm
        self.value = value
    }
}
