extension W3C.CSP3 {
    /// The value of a `Content-Security-Policy` or `Content-Security-Policy-Report-Only` header field: a list of
    /// policies, each of which is enforced.
    public struct Header: Sendable, Hashable {
        /// The policies, none of them empty.
        public let policies: [Policy]

        /// A header of the policies given. Policies without directives are left out.
        public init(_ policies: [Policy]) {
            self.policies = policies.filter { !$0.directives.isEmpty }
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
    /// The field value: each policy, serialized, joined by `, `.
    public var value: String {
        policies.map(\.serialized).joined(separator: ", ")
    }

    /// Parses a field value as "parse a response's Content Security Policies" does: the value is split on `,`, each
    /// piece is parsed as a serialized policy, and policies without directives are left out. Parsing never fails.
    ///
    /// Several header fields of the same name combine into one value joined by `,`, so their policies are read in
    /// order.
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
