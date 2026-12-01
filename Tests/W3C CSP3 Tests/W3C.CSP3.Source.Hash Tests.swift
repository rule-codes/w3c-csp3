import Testing
import W3C_CSP3

enum `W3C.CSP3.Source.Hash Tests` {}

extension `W3C.CSP3.Source.Hash Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
    }
}

/// The expected values were computed outside Swift, with
/// `printf '%s' "alert('Hello, world.');" | openssl dgst -sha256 -binary | base64` and its SHA-384 and SHA-512
/// variants.
extension `W3C.CSP3.Source.Hash Tests`.Test.Unit {

    static let script = "alert('Hello, world.');"

    @Test
    func `SHA-256 of a known script`() {
        let hash = W3C.CSP3.Source.Hash(.sha256, of: Self.script)
        #expect(hash.serialized == "'sha256-qznLcsROx4GACP2dm0UCKCzCG+HiZ1guq6ZZDob/Tng='")
    }

    @Test
    func `SHA-384 of a known script`() {
        let hash = W3C.CSP3.Source.Hash(.sha384, of: Self.script)
        #expect(hash.serialized == "'sha384-H8BRh8j48O9oYatfu5AZzq6A9RINhZO5H16dQZngK7T62em8MUt1FLm52t+eX6xO'")
    }

    @Test
    func `SHA-512 of a known script`() {
        let hash = W3C.CSP3.Source.Hash(.sha512, of: Self.script)
        #expect(
            hash.serialized
                == "'sha512-Q2bFTOhEALkN8hOms2FKTDLy7eugP2zFZ1T8LCvX42Fp3WoNr3bjZSAHeOsHrbV1Fu9/A0EzCinRE7Af1ofPrw=='"
        )
    }

    @Test
    func `the hash of empty content is the digest of no bytes`() {
        #expect(W3C.CSP3.Source.Hash(.sha256, of: "").value == "47DEQpj8HBSa+/TImW+5JCeuQeRkm5NMpJWZG3hSuFU=")
    }

    @Test
    func `a hash of bytes equals the hash of the same text`() {
        let bytes = [Byte](utf8: Self.script)
        #expect(W3C.CSP3.Source.Hash(.sha512, of: bytes) == W3C.CSP3.Source.Hash(.sha512, of: Self.script))
    }

    @Test
    func `a computed hash parses back equal`() throws {
        for algorithm in W3C.CSP3.Source.Hash.Algorithm.allCases {
            let source = W3C.CSP3.Source.hash(algorithm, of: Self.script)
            #expect(try W3C.CSP3.Source(parsing: source.serialized) == source)
        }
    }
}
