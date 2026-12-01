import Testing
import W3C_CSP3

enum `W3C.CSP3.Header Tests` {}

extension `W3C.CSP3.Header Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
    }
}

extension `W3C.CSP3.Header Tests`.Test.Unit {

    @Test
    func `the header names`() {
        #expect(W3C.CSP3.Header.name == "Content-Security-Policy")
        #expect(W3C.CSP3.Header.reportOnlyName == "Content-Security-Policy-Report-Only")
    }

    @Test
    func `policies are joined by a comma and split on it`() {
        let header = W3C.CSP3.Header(
            W3C.CSP3.Policy(.defaultSrc(.`self`)),
            W3C.CSP3.Policy(.imgSrc(.none))
        )
        #expect(header.value == "default-src 'self', img-src 'none'")
        #expect(W3C.CSP3.Header(parsing: header.value) == header)
    }

    @Test
    func `empty policies are left out`() {
        #expect(W3C.CSP3.Header(parsing: " , default-src 'self',;,").value == "default-src 'self'")
        #expect(W3C.CSP3.Header(W3C.CSP3.Policy(), W3C.CSP3.Policy(.baseURI(.none))).policies.count == 1)
    }
}
