extension W3C.CSP3 {
    /// A policy: an ordered set of directives, at most one for each name.
    public struct Policy: Sendable, Hashable {
        public private(set) var directives: [Directive]

        /// A policy of the directives given, in order. When two have the same name, the first is kept, as when a
        /// policy is parsed.
        public init(_ directives: [Directive]) {
            self.directives = []
            for directive in directives where self[directive.name] == nil {
                self.directives.append(directive)
            }
        }

        public init(_ directives: Directive...) {
            self.init(directives)
        }
    }
}

extension W3C.CSP3.Policy {
    /// The directive with this name, or `nil` when the policy has none.
    public subscript(name: W3C.CSP3.Directive.Name) -> W3C.CSP3.Directive? {
        directives.first { $0.name == name }
    }

    /// Replaces the directive with the same name in place, or appends the directive when the policy has none.
    public mutating func set(_ directive: W3C.CSP3.Directive) {
        if let index = directives.firstIndex(where: { $0.name == directive.name }) {
            directives[index] = directive
        } else {
            directives.append(directive)
        }
    }

    /// Removes the directive with this name, if the policy has one.
    public mutating func remove(_ name: W3C.CSP3.Directive.Name) {
        directives.removeAll { $0.name == name }
    }
}

extension W3C.CSP3.Policy {
    /// The serialized policy: each directive, joined by `; `.
    public var serialized: String {
        directives.map(\.serialized).joined(separator: "; ")
    }

    /// Parses a serialized policy as the specification's "parse a serialized CSP" does.
    ///
    /// Parsing never fails. The text is split on `;`. A piece that is empty after trimming ASCII whitespace, or that
    /// holds a character outside ASCII, is skipped. The name is lowercased, and a directive whose name is already in
    /// the policy is skipped. The value is the rest split on ASCII whitespace. Beyond the specification, a directive
    /// whose name is not `1*( ALPHA / DIGIT / "-" )` is skipped, and value tokens holding `,` or a control character
    /// are dropped, so that every parsed policy can be serialized again.
    public init(parsing serialized: some StringProtocol) {
        var directives: [W3C.CSP3.Directive] = []
        for piece in Substring(serialized).split(separator: ";", omittingEmptySubsequences: false) {
            let token = W3C.CSP3.Grammar.trimmingWhitespace(piece)
            guard !token.isEmpty, W3C.CSP3.Grammar.isASCII(token) else { continue }
            let parts = W3C.CSP3.Grammar.splitOnWhitespace(token)
            guard let first = parts.first, let name = W3C.CSP3.Directive.Name(rawValue: String(first)) else {
                continue
            }
            guard !directives.contains(where: { $0.name == name }) else { continue }
            let value = parts.dropFirst().map(String.init).filter {
                $0.utf8.allSatisfy(W3C.CSP3.Grammar.isValueCharacter)
            }
            directives.append(W3C.CSP3.Directive(unchecked: name, value))
        }
        self.directives = directives
    }
}

extension W3C.CSP3.Policy: CustomStringConvertible {
    public var description: String { serialized }
}
