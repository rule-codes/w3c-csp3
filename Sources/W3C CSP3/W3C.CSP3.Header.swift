extension W3C.CSP3 {
    public struct Header: Sendable, Hashable {
        public let policies: [Policy]

        public init(_ policies: [Policy]) {
            self.policies =
                policies.contains { $0.directives.isEmpty } ? policies.filter { !$0.directives.isEmpty } : policies
        }

        public init(_ policies: Policy...) {
            self.init(policies)
        }
    }
}

extension W3C.CSP3.Header {
    public static let name = "Content-Security-Policy"
    public static let reportOnlyName = "Content-Security-Policy-Report-Only"
}

extension W3C.CSP3.Header {
    public var value: String {
        var result = ""
        for (index, policy) in policies.enumerated() {
            if index > 0 { result += ", " }
            policy.write(into: &result)
        }
        return result
    }

    public init(parsing value: some StringProtocol) {
        self.init(
            Substring(value).split(separator: ",", omittingEmptySubsequences: false).map {
                W3C.CSP3.Policy(parsing: $0)
            }
        )
    }
}

extension W3C.CSP3.Header: CustomStringConvertible {
    public var description: String { value }
}
