import Testing
import W3C_CSP3

/// Examples from https://www.w3.org/TR/CSP3/, as header field values with the field name removed.
enum `W3C.CSP3 Specification Examples Tests` {}

extension `W3C.CSP3 Specification Examples Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
    }
}

extension `W3C.CSP3 Specification Examples Tests`.Test.Unit {

    /// Policies that are already in canonical form: parsing and serializing gives the same text, and every value
    /// token is a source expression.
    @Test(arguments: [
        "script-src https://cdn.example.com/scripts/; object-src 'none'",
        "child-src https://example.com/",
        "connect-src https://example.com/",
        "default-src 'self'",
        "default-src 'self'; script-src-elem https://example.com",
        "font-src https://example.com/",
        "frame-src https://example.com/",
        "img-src https://example.com/",
        "manifest-src https://example.com/",
        "media-src https://example.com/",
        "object-src https://example.com/",
        "worker-src https://example.com/",
        "script-src 'nonce-DhcnhD3khTMePgXwdayK9BsMqXjhguVV' 'strict-dynamic'",
        "script-src 'unsafe-hashes' 'sha256-jzgBGA4UWFFmpOBq0JpdsySukE1FrEN5bUpoK8Z29fY='",
        "script-src 'sha256-abc123' 'sha512-321cba'",
        "img-src 'none'; script-src 'none'; font-src 'none'",
        "default-src 'none'; img-src *",
        "script-src 'self' 'report-sha256'",
    ])
    func `a policy from the specification round-trips`(text: String) {
        let policy = W3C.CSP3.Policy(parsing: text)
        #expect(policy.serialized == text)
        for directive in policy.directives {
            #expect(directive.sources.count == directive.value.count, "\(directive)")
        }
    }

    @Test
    func `report-to takes a token, not a source list`() throws {
        let policy = W3C.CSP3.Policy(
            parsing: "script-src 'self';\n                         report-to csp-reporting-endpoint"
        )
        #expect(policy.serialized == "script-src 'self'; report-to csp-reporting-endpoint")
        #expect(policy[.reportTo]?.value == ["csp-reporting-endpoint"])
    }

    @Test
    func `the trailing semicolon and line breaks of a multi-line policy are ignored`() {
        let header = W3C.CSP3.Header(
            parsing: """
                default-src 'self' http://example.com http://example.net;
                                         connect-src 'none';,connect-src http://example.com/;
                                         script-src http://example.com/
                """
        )
        #expect(
            header.policies.map(\.serialized) == [
                "default-src 'self' http://example.com http://example.net; connect-src 'none'",
                "connect-src http://example.com/; script-src http://example.com/",
            ]
        )
    }

    @Test
    func `the 'unsafe-hashes' example is the SHA-256 of the handler`() {
        #expect(
            W3C.CSP3.Source.hash(.sha256, of: "doSubmit()").serialized
                == "'sha256-jzgBGA4UWFFmpOBq0JpdsySukE1FrEN5bUpoK8Z29fY='"
        )
    }

    @Test
    func `the placeholders in the strict-dynamic examples are not source expressions`() throws {
        let policy = W3C.CSP3.Policy(
            parsing: "script-src 'strict-dynamic' 'sha256-{HASHED_INLINE_SCRIPT}'; base-uri 'self';"
        )
        #expect(policy[.scriptSrc]?.sources == [.strictDynamic])
        #expect(policy[.baseURI]?.sources == [.`self`])
    }

    @Test
    func `the source expressions the grammar lists as examples`() throws {
        for text in [
            "https:", "custom-scheme:", "another.custom-scheme:",
            "example.com", "*.example.com", "https://*.example.com:12/path/to/file.js",
        ] {
            #expect(try W3C.CSP3.Source(parsing: text).serialized == text)
        }
    }

    @Test
    func `the webrtc directive keeps its value`() {
        #expect(W3C.CSP3.Policy(parsing: "webrtc 'block'")[.webrtc]?.value == ["'block'"])
    }
}
