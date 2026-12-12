extension W3C.CSP3 {
    public struct Directive: Sendable, Hashable {
        public let name: Name
        public let value: [String]

        public init(_ name: Name, _ value: [String]) throws(Error) {
            for token in value {
                guard !token.isEmpty, token.utf8.allSatisfy(Grammar.isValueCharacter) else {
                    throw .invalidValue(token)
                }
            }
            self.init(unchecked: name, value)
        }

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
    public var sources: [W3C.CSP3.Source] {
        value.compactMap { token in
            do throws(W3C.CSP3.Source.Error) {
                return try W3C.CSP3.Source(parsing: token)
            } catch {
                return nil
            }
        }
    }

    public var serialized: String {
        var result = ""
        write(into: &result)
        return result
    }

    func write(into result: inout String) {
        result += name.description
        for token in value {
            result += " "
            result += token
        }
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

    public static let upgradeInsecureRequests = Self(unchecked: .upgradeInsecureRequests, [])
}
