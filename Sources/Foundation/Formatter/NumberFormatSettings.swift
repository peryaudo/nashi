// SPDX-License-Identifier: Apache-2.0
// Only explicit changes persist across locale and style changes. The remaining
// values come from ICU for the current pattern (docs/spec/Foundation/NumberFormatter.md).

import FoundationEssentials
internal import _FoundationICU

struct NumberFormatState: @unchecked Sendable {
    var settings = NumberSettings()
    var attributes: [String: [String: Any]] = [:]
}

enum StoredNumber: Codable {
    case integer(Int64), unsigned(UInt64), float(Float), double(Double)

    init(_ number: NSNumber) {
        switch number.contents {
        case .integer(let n): self = .integer(n)
        case .unsigned(let n): self = .unsigned(n)
        case .float(let n): self = .float(n)
        case .double(let n): self = .double(n)
        }
    }

    var number: NSNumber {
        switch self {
        case .integer(let n): NSNumber(value: n)
        case .unsigned(let n): NSNumber(value: n)
        case .float(let n): NSNumber(value: n)
        case .double(let n): NSNumber(value: n)
        }
    }
}

struct NumberSettings: Codable {
    var locale = Locale.current
    var behavior = NumberFormatter.Behavior.behavior10_4.rawValue
    var styleValue = NumberFormatter.Style.none.rawValue
    var contextValue = Formatter.Context.unknown.rawValue
    var rounding = NumberFormatter.RoundingMode.halfEven.rawValue
    var padding = NumberFormatter.PadPosition.beforePrefix.rawValue
    var style: NumberFormatter.Style { NumberFormatter.Style(rawValue: styleValue)! }
    var context: Formatter.Context { Formatter.Context(rawValue: contextValue)! }
    var positive, negative, zeroSymbol: String?
    var positiveInfinitySymbol = "+∞"
    var negativeInfinitySymbol = "-∞"
    var nilSymbol = ""
    var allowsFloats = true
    var isLenient = false
    var isPartialStringValidationEnabled = false
    var generatesDecimalNumbers = false
    var increment, multiplier, minimum, maximum: StoredNumber?
    var symbols: [Int: String] = [:]
    var texts: [Int: String] = [:]
    private(set) var attributes: [Int: Int] = [:]

    subscript(_ key: UNumberFormatAttribute) -> Int? {
        get { attributes[Int(key.rawValue)] }
        set { attributes[Int(key.rawValue)] = newValue }
    }

    mutating func set(_ key: UNumberFormatAttribute, _ value: Int) {
        let significant = key == UNUM_MIN_SIGNIFICANT_DIGITS || key == UNUM_MAX_SIGNIFICANT_DIGITS
        if significant { self[UNUM_SIGNIFICANT_DIGITS_USED] = 1 }
        let limit = significant && value == 0 ? 1 : value
        self[key] = limit
        guard limit >= 0 else { return }
        for (low, high) in [(UNUM_MIN_INTEGER_DIGITS, UNUM_MAX_INTEGER_DIGITS),
                            (UNUM_MIN_FRACTION_DIGITS, UNUM_MAX_FRACTION_DIGITS),
                            (UNUM_MIN_SIGNIFICANT_DIGITS, UNUM_MAX_SIGNIFICANT_DIGITS)] {
            if key == low, let other = self[high], other >= 0 && other < limit { self[high] = limit }
            if key == high, let other = self[low], other > limit { self[low] = limit }
        }
    }
}
