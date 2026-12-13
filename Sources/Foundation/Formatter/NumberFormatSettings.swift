// SPDX-License-Identifier: Apache-2.0
// Only explicit changes persist across locale and style changes. The remaining
// values come from ICU for the current pattern (docs/spec/Foundation/NumberFormatter.md).

import FoundationEssentials
internal import _FoundationICU

struct NumberFormatState: @unchecked Sendable {
    var settings = NumberSettings()
    var attributes: [String: [String: Any]] = [:]
}

enum StoredNumber {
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

struct NumberSettings {
    var locale = Locale.current
    var behavior = NumberFormatter.Behavior.behavior10_4.rawValue
    var styleValue = NumberFormatter.Style.none.rawValue
    var contextValue = Formatter.Context.unknown.rawValue
    var rounding = NumberFormatter.RoundingMode.halfEven.rawValue
    var padding = NumberFormatter.PadPosition.beforePrefix.rawValue
    var style: NumberFormatter.Style { NumberFormatter.Style(rawValue: styleValue)! }
    var context: Formatter.Context { Formatter.Context(rawValue: contextValue)! }
    var positive: String? {
        didSet {
            if positive == nil {
                attributes.merge(beforePattern) { current, _ in current }
                beforePattern.removeAll()
            } else {
                beforePattern.merge(attributes) { _, current in current }
                attributes.removeAll()
            }
        }
    }
    var negative, zeroSymbol: String?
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
    fileprivate(set) var attributes: [Int: Int] = [:]
    // An earlier limit still reads back even when the pattern replaces it for output.
    fileprivate(set) var beforePattern: [Int: Int] = [:]

    subscript(_ key: UNumberFormatAttribute) -> Int? {
        get { attributes[Int(key.rawValue)] ?? beforePattern[Int(key.rawValue)] }
        set {
            beforePattern[Int(key.rawValue)] = nil
            attributes[Int(key.rawValue)] = newValue
        }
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

// Preserve explicit overrides separately from the defaults computed by ICU.
// See NumberFormatter.md, coding_round_trip and coding_round_trip_symbols.
extension NumberFormatState {
    func encode(with coder: NSCoder) {
        coder.encode(settings.locale.identifier, forKey: "locale")
        coder.encode(Int(bitPattern: settings.behavior), forKey: "behavior")
        coder.encode(Int(bitPattern: settings.styleValue), forKey: "style")
        coder.encode(settings.contextValue, forKey: "context")
        coder.encode(Int(bitPattern: settings.rounding), forKey: "rounding")
        coder.encode(Int(bitPattern: settings.padding), forKey: "padding")
        coder.encode(settings.positive, forKey: "positiveFormat")
        coder.encode(settings.negative, forKey: "negativeFormat")
        coder.encode(settings.zeroSymbol, forKey: "zeroSymbol")
        coder.encode(settings.positiveInfinitySymbol, forKey: "positiveInfinitySymbol")
        coder.encode(settings.negativeInfinitySymbol, forKey: "negativeInfinitySymbol")
        coder.encode(settings.nilSymbol, forKey: "nilSymbol")
        coder.encode(settings.allowsFloats, forKey: "allowsFloats")
        coder.encode(settings.isLenient, forKey: "isLenient")
        coder.encode(settings.isPartialStringValidationEnabled, forKey: "isPartialStringValidationEnabled")
        coder.encode(settings.generatesDecimalNumbers, forKey: "generatesDecimalNumbers")
        coder.encode(settings.increment?.number, forKey: "roundingIncrement")
        coder.encode(settings.multiplier?.number, forKey: "multiplier")
        coder.encode(settings.minimum?.number, forKey: "minimum")
        coder.encode(settings.maximum?.number, forKey: "maximum")
        coder.encode(settings.symbols, forKey: "symbols")
        coder.encode(settings.texts, forKey: "texts")
        coder.encode(settings.attributes, forKey: "attributes")
        coder.encode(settings.beforePattern, forKey: "beforePattern")
        coder.encode(attributes, forKey: "textAttributes")
    }

    init?(coder: NSCoder) {
        guard let locale = coder.decodeObject(forKey: "locale") as? String,
              let positiveInfinity = coder.decodeObject(forKey: "positiveInfinitySymbol") as? String,
              let negativeInfinity = coder.decodeObject(forKey: "negativeInfinitySymbol") as? String,
              let nilSymbol = coder.decodeObject(forKey: "nilSymbol") as? String,
              let symbols = coder.decodeObject(forKey: "symbols") as? [Int: String],
              let texts = coder.decodeObject(forKey: "texts") as? [Int: String],
              let limits = coder.decodeObject(forKey: "attributes") as? [Int: Int],
              let textAttributes = coder.decodeObject(forKey: "textAttributes") as? [String: [String: Any]]
        else { return nil }
        settings.locale = Locale(identifier: locale)
        settings.behavior = UInt(bitPattern: coder.decodeInteger(forKey: "behavior"))
        settings.styleValue = UInt(bitPattern: coder.decodeInteger(forKey: "style"))
        settings.contextValue = coder.decodeInteger(forKey: "context")
        settings.rounding = UInt(bitPattern: coder.decodeInteger(forKey: "rounding"))
        settings.padding = UInt(bitPattern: coder.decodeInteger(forKey: "padding"))
        settings.positive = coder.decodeObject(forKey: "positiveFormat") as? String
        settings.negative = coder.decodeObject(forKey: "negativeFormat") as? String
        settings.zeroSymbol = coder.decodeObject(forKey: "zeroSymbol") as? String
        settings.positiveInfinitySymbol = positiveInfinity
        settings.negativeInfinitySymbol = negativeInfinity
        settings.nilSymbol = nilSymbol
        settings.allowsFloats = coder.decodeBool(forKey: "allowsFloats")
        settings.isLenient = coder.decodeBool(forKey: "isLenient")
        settings.isPartialStringValidationEnabled = coder.decodeBool(forKey: "isPartialStringValidationEnabled")
        settings.generatesDecimalNumbers = coder.decodeBool(forKey: "generatesDecimalNumbers")
        func number(_ key: String) -> StoredNumber? {
            (coder.decodeObject(forKey: key) as? NSNumber).map(StoredNumber.init)
        }
        settings.increment = number("roundingIncrement")
        settings.multiplier = number("multiplier")
        settings.minimum = number("minimum")
        settings.maximum = number("maximum")
        settings.symbols = symbols
        settings.texts = texts
        settings.attributes = limits
        if coder.containsValue(forKey: "beforePattern") {
            guard let earlier = coder.decodeObject(forKey: "beforePattern") as? [Int: Int] else { return nil }
            settings.beforePattern = earlier
        }
        attributes = textAttributes
        guard coder.error == nil else { return nil }
    }
}
