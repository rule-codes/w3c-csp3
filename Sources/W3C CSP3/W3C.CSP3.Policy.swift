extension W3C.CSP3 {
    public struct Policy: Sendable, Hashable {
        public private(set) var directives: [Directive]

        public init(_ directives: [Directive]) {
            let distinct = directives.indices.allSatisfy { index in
                !directives[..<index].contains { $0.name == directives[index].name }
            }
            guard !distinct else {
                self.directives = directives
                return
            }
            self.directives = []
            self.directives.reserveCapacity(directives.count)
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
    public subscript(name: W3C.CSP3.Directive.Name) -> W3C.CSP3.Directive? {
        directives.first { $0.name == name }
    }

    public mutating func set(_ directive: W3C.CSP3.Directive) {
        if let index = directives.firstIndex(where: { $0.name == directive.name }) {
            directives[index] = directive
        } else {
            directives.append(directive)
        }
    }

    public mutating func remove(_ name: W3C.CSP3.Directive.Name) {
        directives.removeAll { $0.name == name }
    }
}

extension W3C.CSP3.Policy {
    public var serialized: String {
        var result = ""
        write(into: &result)
        return result
    }

    func write(into result: inout String) {
        for (index, directive) in directives.enumerated() {
            if index > 0 { result += "; " }
            directive.write(into: &result)
        }
    }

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
