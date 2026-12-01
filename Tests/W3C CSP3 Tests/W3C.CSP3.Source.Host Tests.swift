import Testing
import W3C_CSP3

enum `W3C.CSP3.Source.Host Tests` {}

extension `W3C.CSP3.Source.Host Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `W3C.CSP3.Source.Host Tests`.Test.Unit {

    @Test
    func `a pattern holds an RFC 3986 host`() throws {
        let host = try IETF.RFC.`3986`.URI.Host("Example.COM")
        let pattern = try W3C.CSP3.Source.Host.Pattern(host)
        #expect(pattern.host == .registeredName("example.com"))
        #expect(pattern.match == .host)
        #expect(pattern.serialized == "example.com")
        #expect(try W3C.CSP3.Source.Host.Pattern(host, match: .subdomains).serialized == "*.example.com")
    }

    @Test
    func `the star pattern has no host`() throws {
        let pattern = try W3C.CSP3.Source.Host.Pattern(parsing: "*")
        #expect(pattern == .any)
        #expect(pattern.host == nil)
        #expect(pattern.serialized == "*")
    }

    @Test
    func `an IPv4 address is an RFC 3986 IPv4 host`() throws {
        let source = try W3C.CSP3.Source.Host(parsing: "http://127.0.0.1:8080/")
        #expect(source.host.host?.ipv4Address != nil)
        #expect(source.host.host?.isLoopback == true)
        #expect(source.serialized == "http://127.0.0.1:8080/")
    }

    @Test
    func `a host source built from its parts serializes them in order`() throws {
        let source = try W3C.CSP3.Source.Host(
            W3C.CSP3.Source.Host.Pattern(IETF.RFC.`3986`.URI.Host("cdn.example.com"), match: .subdomains),
            scheme: .https,
            port: .any,
            path: ["scripts", ""]
        )
        #expect(source.serialized == "https://*.cdn.example.com:*/scripts/")
        #expect(try W3C.CSP3.Source.Host(parsing: source.serialized) == source)
    }

    @Test
    func `the path is an RFC 3986 path`() throws {
        let source = try W3C.CSP3.Source.Host(parsing: "example.com/a%20b/c.js")
        #expect(source.path == (try IETF.RFC.`3986`.URI.Path("/a%20b/c.js")))
        #expect(source.path?.segments == ["a%20b", "c.js"])
    }
}

extension `W3C.CSP3.Source.Host Tests`.Test.`Edge Case` {

    @Test
    func `an IPv6 host is refused`() throws {
        let host = try IETF.RFC.`3986`.URI.Host("[::1]")
        #expect(throws: W3C.CSP3.Source.Error.ipv6Host) {
            try W3C.CSP3.Source.Host.Pattern(host)
        }
        #expect(throws: W3C.CSP3.Source.Error.invalidHost("[::1]")) {
            try W3C.CSP3.Source.Host.Pattern(parsing: "[::1]")
        }
    }

    @Test
    func `an RFC 3986 name outside the CSP grammar is refused`() throws {
        let host = try IETF.RFC.`3986`.URI.Host("exa_mple.com")
        #expect(throws: W3C.CSP3.Source.Error.invalidHost("exa_mple.com")) {
            try W3C.CSP3.Source.Host.Pattern(host)
        }
    }

    @Test
    func `a path outside path-absolute or with a delimiter is refused`() throws {
        #expect(throws: W3C.CSP3.Source.Error.invalidPath("a/b")) {
            try W3C.CSP3.Source.Host(.any, path: IETF.RFC.`3986`.URI.Path("a/b"))
        }
        #expect(throws: W3C.CSP3.Source.Error.invalidPath("//a")) {
            try W3C.CSP3.Source.Host(.any, path: IETF.RFC.`3986`.URI.Path("//a"))
        }
        #expect(throws: W3C.CSP3.Source.Error.invalidPath("/a;b")) {
            try W3C.CSP3.Source.Host(.any, path: ["a;b"])
        }
        #expect(throws: W3C.CSP3.Source.Error.invalidPath("/a,b")) {
            try W3C.CSP3.Source.Host(.any, path: ["a,b"])
        }
        #expect(throws: Never.self) {
            try W3C.CSP3.Source.Host(.any, path: ["a", "b"])
        }
    }
}
