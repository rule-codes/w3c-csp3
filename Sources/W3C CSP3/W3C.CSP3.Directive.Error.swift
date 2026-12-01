extension W3C.CSP3.Directive {
    public enum Error: Swift.Error, Sendable, Equatable {
        /// A value token that is empty or holds a character `directive-value` does not allow.
        case invalidValue(String)
    }
}
