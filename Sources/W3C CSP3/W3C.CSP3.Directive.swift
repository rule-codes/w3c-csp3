extension W3C.CSP3 {
    /// A directive: a name and a list of value tokens.
    ///
    /// The value is a list of tokens, as the specification models it. A token holds visible ASCII characters other
    /// than `;` and `,`. For a directive whose value is a source list, ``sources`` reads the tokens as source
    /// expressions.
    public struct Directive: Sendable, Hashable {
        public let name: Name
        public let value: [String]

        /// A directive with the value tokens given. Throws when a token is empty or holds a character that
        /// `directive-value` does not allow: whitespace, `;`, `,` or anything outside visible ASCII.
        public init(_ name: Name, _ value: [String]) throws(Error) {
            for token in value {
                guard !token.isEmpty, token.utf8.allSatisfy(Grammar.isValueCharacter) else {
                    throw .invalidValue(token)
                }
            }
            self.init(unchecked: name, value)
        }

        /// A directive whose value is the source list given. An empty list is serialized as `'none'`.
        public init(_ name: Name, sources: [Source]) {
            self.init(unchecked: name, sources.isEmpty ? [Source.none.serialized] : sources.map(\.serialized))
        }

        init(unchecked name: Name, _ value: [String]) {
            self.name = name
            self.value = value
        }
    }
}

extension W3C.CSP3.Directive {
    /// The value tokens that are source expressions, read in order. Tokens that are not are left out.
    public var sources: [W3C.CSP3.Source] {
        value.compactMap { token in
            do throws(W3C.CSP3.Source.Error) {
                return try W3C.CSP3.Source(parsing: token)
            } catch {
                return nil
            }
        }
    }

    /// The directive as it is written in a policy: the name, then each value token after a space.
    public var serialized: String {
        ([name.description] + value).joined(separator: " ")
    }
}

extension W3C.CSP3.Directive: CustomStringConvertible {
    public var description: String { serialized }
}

extension W3C.CSP3.Directive {
    public static func defaultSrc(_ sources: W3C.CSP3.Source...) -> Self { .init(.defaultSrc, sources: sources) }
    public static func scriptSrc(_ sources: W3C.CSP3.Source...) -> Self { .init(.scriptSrc, sources: sources) }
    public static func scriptSrcElem(_ sources: W3C.CSP3.Source...) -> Self { .init(.scriptSrcElem, sources: sources) }
    public static func scriptSrcAttr(_ sources: W3C.CSP3.Source...) -> Self { .init(.scriptSrcAttr, sources: sources) }
    public static func styleSrc(_ sources: W3C.CSP3.Source...) -> Self { .init(.styleSrc, sources: sources) }
    public static func styleSrcElem(_ sources: W3C.CSP3.Source...) -> Self { .init(.styleSrcElem, sources: sources) }
    public static func styleSrcAttr(_ sources: W3C.CSP3.Source...) -> Self { .init(.styleSrcAttr, sources: sources) }
    public static func imgSrc(_ sources: W3C.CSP3.Source...) -> Self { .init(.imgSrc, sources: sources) }
    public static func fontSrc(_ sources: W3C.CSP3.Source...) -> Self { .init(.fontSrc, sources: sources) }
    public static func connectSrc(_ sources: W3C.CSP3.Source...) -> Self { .init(.connectSrc, sources: sources) }
    public static func mediaSrc(_ sources: W3C.CSP3.Source...) -> Self { .init(.mediaSrc, sources: sources) }
    public static func objectSrc(_ sources: W3C.CSP3.Source...) -> Self { .init(.objectSrc, sources: sources) }
    public static func childSrc(_ sources: W3C.CSP3.Source...) -> Self { .init(.childSrc, sources: sources) }
    public static func frameSrc(_ sources: W3C.CSP3.Source...) -> Self { .init(.frameSrc, sources: sources) }
    public static func workerSrc(_ sources: W3C.CSP3.Source...) -> Self { .init(.workerSrc, sources: sources) }
    public static func manifestSrc(_ sources: W3C.CSP3.Source...) -> Self { .init(.manifestSrc, sources: sources) }
    public static func frameAncestors(_ sources: W3C.CSP3.Source...) -> Self {
        .init(.frameAncestors, sources: sources)
    }
    public static func baseURI(_ sources: W3C.CSP3.Source...) -> Self { .init(.baseURI, sources: sources) }
    public static func formAction(_ sources: W3C.CSP3.Source...) -> Self { .init(.formAction, sources: sources) }

    /// `upgrade-insecure-requests`, from Upgrade Insecure Requests. It has no value.
    public static let upgradeInsecureRequests = Self(unchecked: .upgradeInsecureRequests, [])
}
