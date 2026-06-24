import Foundation

enum NumberParser {
    static func parse(_ value: String) -> NSNumber? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        if let intValue = Int64(trimmed), String(intValue) == trimmed {
            return NSNumber(value: intValue)
        }

        guard let doubleValue = Double(trimmed), doubleValue.isFinite else {
            return nil
        }

        return NSNumber(value: doubleValue)
    }
}
