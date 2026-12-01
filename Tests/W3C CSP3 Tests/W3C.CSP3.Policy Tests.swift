import Testing
import W3C_CSP3

enum `W3C.CSP3.Policy Tests` {}

extension `W3C.CSP3.Policy Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }

    /// A policy that covers every directive the package names a constructor for.
    static func typical() throws(W3C.CSP3.Source.Error) -> W3C.CSP3.Policy {
        W3C.CSP3.Policy(
            .defaultSrc(.`self`),
            .scriptSrc(.`self`, try .nonce("rAnd0m"), .strictDynamic, .hash(.sha256, of: "alert('Hello, world.');")),
            .styleSrc(.`self`, .unsafeInline, try .host("https://fonts.googleapis.com")),
            .imgSrc(.`self`, try .scheme("data"), try .host("*.example.com")),
            .fontSrc(.`self`, try .host("https://fonts.gstatic.com")),
            .connectSrc(.`self`, try .host("wss://api.example.com:8443/socket/")),
            .mediaSrc(.none),
            .objectSrc(.none),
            .frameSrc(try .host("https://www.youtube-nocookie.com")),
            .frameAncestors(.none),
            .baseURI(.`self`),
            .formAction(.`self`),
            .manifestSrc(.`self`),
            .workerSrc(.`self`, try .scheme("blob")),
            .upgradeInsecureRequests
        )
    }

    static let typicalSerialized =
        "default-src 'self'; "
        + "script-src 'self' 'nonce-rAnd0m' 'strict-dynamic' 'sha256-qznLcsROx4GACP2dm0UCKCzCG+HiZ1guq6ZZDob/Tng='; "
        + "style-src 'self' 'unsafe-inline' https://fonts.googleapis.com; "
        + "img-src 'self' data: *.example.com; "
        + "font-src 'self' https://fonts.gstatic.com; "
        + "connect-src 'self' wss://api.example.com:8443/socket/; "
        + "media-src 'none'; "
        + "object-src 'none'; "
        + "frame-src https://www.youtube-nocookie.com; "
        + "frame-ancestors 'none'; "
        + "base-uri 'self'; "
        + "form-action 'self'; "
        + "manifest-src 'self'; "
        + "worker-src 'self' blob:; "
        + "upgrade-insecure-requests"
}

extension `W3C.CSP3.Policy Tests`.Test.Unit {

    @Test
    func `a typical policy serializes to the expected header value`() throws {
        #expect(try `W3C.CSP3.Policy Tests`.typical().serialized == `W3C.CSP3.Policy Tests`.typicalSerialized)
    }

    @Test
    func `a typical policy parses back equal`() throws {
        let policy = try `W3C.CSP3.Policy Tests`.typical()
        #expect(W3C.CSP3.Policy(parsing: policy.serialized) == policy)
        #expect(W3C.CSP3.Policy(parsing: `W3C.CSP3.Policy Tests`.typicalSerialized) == policy)
    }

    @Test
    func `the parsed source lists read back as typed sources`() throws {
        let policy = W3C.CSP3.Policy(parsing: `W3C.CSP3.Policy Tests`.typicalSerialized)
        let connect = try #require(policy[.connectSrc])
        let host = try W3C.CSP3.Source.Host(
            W3C.CSP3.Source.Host.Pattern(IETF.RFC.`3986`.URI.Host("api.example.com")),
            scheme: .wss,
            port: .number(8443),
            path: IETF.RFC.`3986`.URI.Path("/socket/")
        )
        #expect(connect.sources == [.`self`, .host(host)])
        #expect(policy[.upgradeInsecureRequests]?.value == [])
        #expect(policy[.reportTo] == nil)
    }

    @Test
    func `set replaces a directive in place and appends a new one`() {
        var policy = W3C.CSP3.Policy(.defaultSrc(.none), .imgSrc(.`self`))
        policy.set(.defaultSrc(.`self`))
        policy.set(.upgradeInsecureRequests)
        #expect(policy.serialized == "default-src 'self'; img-src 'self'; upgrade-insecure-requests")
        policy.remove(.imgSrc)
        #expect(policy.serialized == "default-src 'self'; upgrade-insecure-requests")
    }

    @Test
    func `an empty source list is written as none`() {
        #expect(W3C.CSP3.Directive(.objectSrc, sources: []).serialized == "object-src 'none'")
    }
}

extension `W3C.CSP3.Policy Tests`.Test.`Edge Case` {

    @Test
    func `parsing lowercases names, collapses whitespace and skips empty pieces`() {
        let policy = W3C.CSP3.Policy(parsing: " ;; SCRIPT-SRC\t'self'   https://a.example \n;  ;img-src *;")
        #expect(policy.serialized == "script-src 'self' https://a.example; img-src *")
    }

    @Test
    func `the first directive of a name wins`() {
        let policy = W3C.CSP3.Policy(parsing: "script-src 'none'; script-src 'self'")
        #expect(policy.serialized == "script-src 'none'")
        #expect(W3C.CSP3.Policy(.scriptSrc(.none), .scriptSrc(.`self`)).serialized == "script-src 'none'")
    }

    @Test
    func `a directive with a character outside ASCII is skipped`() {
        let policy = W3C.CSP3.Policy(parsing: "img-src https://ü.example; script-src 'self'")
        #expect(policy.serialized == "script-src 'self'")
    }

    @Test
    func `a directive whose name is outside the grammar is skipped`() {
        #expect(W3C.CSP3.Policy(parsing: "img_src 'self'; font-src 'self'").serialized == "font-src 'self'")
    }

    @Test
    func `tokens that are not source expressions stay in the value but not in sources`() throws {
        let policy = W3C.CSP3.Policy(parsing: "script-src 'strict-dynamic' 'nonce-{RANDOM}'")
        let directive = try #require(policy[.scriptSrc])
        #expect(directive.value == ["'strict-dynamic'", "'nonce-{RANDOM}'"])
        #expect(directive.sources == [.strictDynamic])
    }

    @Test
    func `a raw directive refuses a token with whitespace, a semicolon or a comma`() throws {
        #expect(throws: W3C.CSP3.Directive.Error.invalidValue("a b")) {
            try W3C.CSP3.Directive(.sandbox, ["a b"])
        }
        #expect(throws: W3C.CSP3.Directive.Error.invalidValue("a;b")) {
            try W3C.CSP3.Directive(.sandbox, ["a;b"])
        }
        #expect(throws: W3C.CSP3.Directive.Error.invalidValue("a,b")) {
            try W3C.CSP3.Directive(.sandbox, ["a,b"])
        }
        #expect(throws: W3C.CSP3.Directive.Error.invalidValue("")) {
            try W3C.CSP3.Directive(.sandbox, [""])
        }
        #expect(try W3C.CSP3.Directive(.sandbox, ["allow-scripts"]).serialized == "sandbox allow-scripts")
    }

    @Test
    func `a directive name is lowercase letters, digits and hyphens`() {
        #expect(W3C.CSP3.Directive.Name(rawValue: "Script-Src") == .scriptSrc)
        #expect(W3C.CSP3.Directive.Name(rawValue: "") == nil)
        #expect(W3C.CSP3.Directive.Name(rawValue: "script src") == nil)
    }
}

extension `W3C.CSP3.Policy Tests`.Test.Unit {

    @Test
    func `the README example`() {
        let policy = W3C.CSP3.Policy(
            .defaultSrc(.`self`),
            .scriptSrc(.`self`, .hash(.sha256, of: "alert('Hello, world.');")),
            .objectSrc(.none),
            .upgradeInsecureRequests
        )
        #expect(
            policy.serialized
                == "default-src 'self'; script-src 'self' 'sha256-qznLcsROx4GACP2dm0UCKCzCG+HiZ1guq6ZZDob/Tng='; "
                + "object-src 'none'; upgrade-insecure-requests"
        )
    }
}
