extension W3C.CSP3.Source.Host {
    public enum Port: Sendable, Hashable {
        case number(UInt16)
        case any
    }
}

extension W3C.CSP3.Source.Host.Port {
    public var serialized: String {
        switch self {
        case .number(let number): String(number)
        case .any: "*"
        }
    }
}
