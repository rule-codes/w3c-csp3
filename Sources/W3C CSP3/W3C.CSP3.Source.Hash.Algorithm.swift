public import FIPS_180_4

extension W3C.CSP3.Source.Hash {
    /// The hash algorithms of `hash-algorithm`.
    public enum Algorithm: Sendable, Hashable, CaseIterable {
        case sha256
        case sha384
        case sha512
    }
}

extension W3C.CSP3.Source.Hash.Algorithm {
    /// The name as it is written in a hash source, such as `sha256`.
    public var name: String {
        switch self {
        case .sha256: "sha256"
        case .sha384: "sha384"
        case .sha512: "sha512"
        }
    }

    /// The algorithm with this name, which must already be in lowercase, or `nil`.
    public init?(name: String) {
        guard let algorithm = Self.allCases.first(where: { $0.name == name }) else { return nil }
        self = algorithm
    }

    public func digest(_ bytes: [Byte]) -> NIST.FIPS.`180`.`4`.Digest {
        switch self {
        case .sha256: NIST.FIPS.`180`.`4`.SHA256.digest(bytes)
        case .sha384: NIST.FIPS.`180`.`4`.SHA384.digest(bytes)
        case .sha512: NIST.FIPS.`180`.`4`.SHA512.digest(bytes)
        }
    }
}
