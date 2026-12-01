extension W3C.CSP3 {
    /// ASCII character classes the CSP grammar uses.
    enum Grammar {}
}

extension W3C.CSP3.Grammar {
    /// ASCII whitespace as the Infra standard defines it: tab, line feed, form feed, carriage return and space.
    static func isWhitespace(_ unit: UInt8) -> Bool {
        unit == 0x09 || unit == 0x0A || unit == 0x0C || unit == 0x0D || unit == 0x20
    }

    static func isAlpha(_ unit: UInt8) -> Bool {
        (unit >= 0x41 && unit <= 0x5A) || (unit >= 0x61 && unit <= 0x7A)
    }

    static func isDigit(_ unit: UInt8) -> Bool {
        unit >= 0x30 && unit <= 0x39
    }

    static func isHexDigit(_ unit: UInt8) -> Bool {
        isDigit(unit) || (unit >= 0x41 && unit <= 0x46) || (unit >= 0x61 && unit <= 0x66)
    }

    static func lowercased(_ unit: UInt8) -> UInt8 {
        (unit >= 0x41 && unit <= 0x5A) ? unit + 0x20 : unit
    }

    static func lowercased(_ text: some StringProtocol) -> String {
        String(decoding: text.utf8.map(lowercased), as: UTF8.self)
    }

    /// `directive-value` characters: visible ASCII except `;` and `,`.
    static func isValueCharacter(_ unit: UInt8) -> Bool {
        unit >= 0x21 && unit <= 0x7E && unit != 0x3B && unit != 0x2C
    }

    /// Splits on runs of ASCII whitespace and drops empty pieces.
    static func splitOnWhitespace(_ text: some StringProtocol) -> [Substring] {
        Substring(text).utf8.split(whereSeparator: isWhitespace).map { Substring($0) }
    }

    static func trimmingWhitespace(_ text: Substring) -> Substring {
        var units = text.utf8[...]
        while let first = units.first, isWhitespace(first) { units = units.dropFirst() }
        while let last = units.last, isWhitespace(last) { units = units.dropLast() }
        return Substring(units)
    }

    static func isASCII(_ text: some StringProtocol) -> Bool {
        text.utf8.allSatisfy { $0 < 0x80 }
    }

    /// `base64-value = 1*( ALPHA / DIGIT / "+" / "/" / "-" / "_" )*2( "=" )`
    static func isBase64Value(_ text: some StringProtocol) -> Bool {
        let units = Array(text.utf8)
        var end = units.count
        var padding = 0
        while end > 0, units[end - 1] == 0x3D, padding < 2 {
            end -= 1
            padding += 1
        }
        guard end > 0 else { return false }
        return units[0..<end].allSatisfy { unit in
            isAlpha(unit) || isDigit(unit) || unit == 0x2B || unit == 0x2F || unit == 0x2D || unit == 0x5F
        }
    }

    static func hasPrefixIgnoringCase(_ text: some StringProtocol, _ prefix: String) -> Bool {
        let units = Array(text.utf8)
        let prefixUnits = Array(prefix.utf8)
        guard units.count >= prefixUnits.count else { return false }
        return zip(units, prefixUnits).allSatisfy { lowercased($0) == lowercased($1) }
    }
}
