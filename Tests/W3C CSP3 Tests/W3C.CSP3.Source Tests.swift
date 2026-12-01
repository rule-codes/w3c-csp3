import Testing
import W3C_CSP3

enum `W3C.CSP3.Source Tests` {}

extension `W3C.CSP3.Source Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `W3C.CSP3.Source Tests`.Test.Unit {

    @Test(arguments: W3C.CSP3.Source.Keyword.allCases)
    func `every keyword round-trips`(keyword: W3C.CSP3.Source.Keyword) throws {
        #expect(try W3C.CSP3.Source(parsing: keyword.serialized) == .keyword(keyword))
    }

    @Test
    func `keywords match in any letter case and serialize in lowercase`() throws {
        #expect(try W3C.CSP3.Source(parsing: "'SELF'") == .`self`)
        #expect(try W3C.CSP3.Source(parsing: "'Unsafe-Inline'").serialized == "'unsafe-inline'")
    }

    @Test
    func `scheme sources`() throws {
        #expect(try W3C.CSP3.Source(parsing: "https:") == .scheme(.https))
        #expect(try W3C.CSP3.Source(parsing: "another.custom-scheme:").serialized == "another.custom-scheme:")
        #expect(try W3C.CSP3.Source(parsing: "HTTPS:").serialized == "https:")
    }

    @Test(arguments: [
        "example.com",
        "*.example.com",
        "https://*.example.com:12/path/to/file.js",
        "*",
        "example.com.",
        "localhost:8080",
        "https://example.com:*",
        "http://127.0.0.1",
        "https://example.com/a%20b/",
        "custom+scheme://host",
    ])
    func `host sources round-trip`(text: String) throws {
        let source = try W3C.CSP3.Source(parsing: text)
        guard case .host = source else {
            Issue.record("\(text) did not parse as a host source")
            return
        }
        #expect(source.serialized == text)
    }

    @Test
    func `a host source splits into its parts`() throws {
        let host = try W3C.CSP3.Source.Host(parsing: "https://*.Example.com:12/path/to/file.js")
        #expect(host.scheme == .https)
        #expect(host.host.host == .registeredName("example.com"))
        #expect(host.host.match == .subdomains)
        #expect(host.host.serialized == "*.example.com")
        #expect(host.port == .number(12))
        #expect(host.path == ["path", "to", "file.js"])
        #expect(host.path?.description == "/path/to/file.js")
    }

    @Test
    func `nonce sources`() throws {
        let source = try W3C.CSP3.Source(parsing: "'nonce-DhcnhD3khTMePgXwdayK9BsMqXjhguVV'")
        #expect(source == .nonce(try .init("DhcnhD3khTMePgXwdayK9BsMqXjhguVV")))
        #expect(try W3C.CSP3.Source(parsing: "'NONCE-abc_-+/=='").serialized == "'nonce-abc_-+/=='")
    }

    @Test
    func `hash sources`() throws {
        let source = try W3C.CSP3.Source(parsing: "'SHA384-abc'")
        #expect(source == .hash(try .init(.sha384, base64: "abc")))
        #expect(source.serialized == "'sha384-abc'")
    }
}

extension `W3C.CSP3.Source Tests`.Test.`Edge Case` {

    @Test
    func `malformed expressions are refused`() {
        #expect(throws: W3C.CSP3.Source.Error.empty) { try W3C.CSP3.Source(parsing: "") }
        #expect(throws: W3C.CSP3.Source.Error.unknownKeyword("'unsafe-everything'")) {
            try W3C.CSP3.Source(parsing: "'unsafe-everything'")
        }
        #expect(throws: W3C.CSP3.Source.Error.unknownKeyword("'md5-abc'")) {
            try W3C.CSP3.Source(parsing: "'md5-abc'")
        }
        #expect(throws: W3C.CSP3.Source.Error.invalidNonce("'nonce-{RANDOM}'")) {
            try W3C.CSP3.Source(parsing: "'nonce-{RANDOM}'")
        }
        #expect(throws: W3C.CSP3.Source.Error.invalidHash("'sha256-a=b'")) {
            try W3C.CSP3.Source(parsing: "'sha256-a=b'")
        }
        #expect(throws: W3C.CSP3.Source.Error.invalidScheme("1http")) { try W3C.CSP3.Source(parsing: "1http:") }
        #expect(throws: W3C.CSP3.Source.Error.invalidHost("exa_mple.com")) {
            try W3C.CSP3.Source(parsing: "exa_mple.com")
        }
        #expect(throws: W3C.CSP3.Source.Error.invalidHost("a.*.com")) { try W3C.CSP3.Source(parsing: "a.*.com") }
        #expect(throws: W3C.CSP3.Source.Error.invalidPort("example.com:99999")) {
            try W3C.CSP3.Source(parsing: "example.com:99999")
        }
        #expect(throws: W3C.CSP3.Source.Error.invalidPath("//x")) { try W3C.CSP3.Source(parsing: "example.com//x") }
        #expect(throws: W3C.CSP3.Source.Error.invalidPath("/a%2")) { try W3C.CSP3.Source(parsing: "example.com/a%2") }
    }

    @Test
    func `base64 values allow at most two padding characters`() {
        #expect(throws: Never.self) { try W3C.CSP3.Source.Nonce("abc==") }
        #expect(throws: W3C.CSP3.Source.Error.invalidNonce("abc===")) { try W3C.CSP3.Source.Nonce("abc===") }
        #expect(throws: W3C.CSP3.Source.Error.invalidNonce("==")) { try W3C.CSP3.Source.Nonce("==") }
    }
}
