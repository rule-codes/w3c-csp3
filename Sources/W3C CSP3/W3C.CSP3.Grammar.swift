extension W3C.CSP3 {
    enum Grammar {}
}

extension W3C.CSP3.Grammar {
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

    static func lowercased(_ text: String) -> String {
        guard text.utf8.contains(where: { $0 >= 0x41 && $0 <= 0x5A }) else { return text }
        return String(decoding: text.utf8.map(lowercased), as: UTF8.self)
    }

    static func isValueCharacter(_ unit: UInt8) -> Bool {
        unit >= 0x21 && unit <= 0x7E && unit != 0x3B && unit != 0x2C
    }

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

    static func isBase64Value(_ text: some StringProtocol) -> Bool {
        var units = Substring(text).utf8[...]
        var padding = 0
        while units.last == 0x3D, padding < 2 {
            units = units.dropLast()
            padding += 1
        }
        guard !units.isEmpty else { return false }
        return units.allSatisfy { unit in
            isAlpha(unit) || isDigit(unit) || unit == 0x2B || unit == 0x2F || unit == 0x2D || unit == 0x5F
        }
    }

    static func hasPrefixIgnoringCase(_ text: some StringProtocol, _ prefix: String) -> Bool {
        guard text.utf8.count >= prefix.utf8.count else { return false }
        return zip(text.utf8, prefix.utf8).allSatisfy { lowercased($0) == lowercased($1) }
    }
}
