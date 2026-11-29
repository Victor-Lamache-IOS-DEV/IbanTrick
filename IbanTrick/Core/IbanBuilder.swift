/// Pure IBAN helpers: normalise a base IBAN, write a secret into its tail, and group for display.
enum IbanBuilder {
    /// Fictional French-format demo IBAN: "FR76" + 23 zeros (27 characters, ungrouped).
    /// Shown grouped as "FR76 0000 0000 0000 0000 0000 000".
    static let defaultBase = "FR76" + String(repeating: "0", count: 23)

    /// Uppercases, strips whitespace and validates the result.
    /// Returns nil unless it starts with two letters, has 15...34 characters of A-Z / 0-9,
    /// and ends with six digits.
    static func normalize(_ raw: String) -> String? {
        let cleaned = Array(raw.uppercased().filter { !$0.isWhitespace })
        guard (15...34).contains(cleaned.count) else { return nil }
        guard cleaned.allSatisfy(isUpperAlphanumeric) else { return nil }
        guard isLetter(cleaned[0]), isLetter(cleaned[1]) else { return nil }
        guard cleaned.suffix(6).allSatisfy(isDigit) else { return nil }
        return String(cleaned)
    }

    /// Replaces the last `count` characters of `base` with `secret`.
    /// `count` is clamped to 2...6. The secret is applied only when its length equals the
    /// clamped count, each value is a digit 0...9, and `base` is already normalised;
    /// otherwise `base` is returned unchanged.
    static func make(base: String, secret: [Int], count: Int) -> String {
        let length = min(max(count, 2), 6)
        guard normalize(base) == base,
              secret.count == length,
              secret.allSatisfy({ (0...9).contains($0) }) else {
            return base
        }
        var chars = Array(base)
        let start = chars.count - length
        for (offset, digit) in secret.enumerated() {
            chars[start + offset] = Character(String(digit))
        }
        return String(chars)
    }

    /// Inserts a space every four characters, for display.
    static func grouped(_ iban: String) -> String {
        var result = ""
        for (index, character) in iban.enumerated() {
            if index > 0 && index % 4 == 0 {
                result.append(" ")
            }
            result.append(character)
        }
        return result
    }

    private static func isLetter(_ c: Character) -> Bool {
        guard let value = c.asciiValue else { return false }
        return (65...90).contains(value)
    }

    private static func isDigit(_ c: Character) -> Bool {
        guard let value = c.asciiValue else { return false }
        return (48...57).contains(value)
    }

    private static func isUpperAlphanumeric(_ c: Character) -> Bool {
        isLetter(c) || isDigit(c)
    }
}
