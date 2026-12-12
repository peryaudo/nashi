// SPDX-License-Identifier: Apache-2.0
// ICU handles number patterns, rounding, locale data and rule-based styles, as in
// swift-foundation's ICULegacyNumberFormatter. Foundation's overrides and input
// rules follow the observations in docs/spec/Foundation/NumberFormatter.md.

import FoundationEssentials
internal import _FoundationICU

final class NumberFormat {
    let settings: NumberSettings
    private let handle: UnsafeMutablePointer<UNumberFormat?>
    private let validRounding: Bool

    init(_ settings: NumberSettings) {
        self.settings = settings
        let increment = settings.increment?.number.doubleValue ?? 0
        validRounding = settings.rounding <= NumberFormatter.RoundingMode.halfUp.rawValue
            && (increment <= 0 || increment.isFinite)
        let style: UNumberFormatStyle
        switch settings.style {
        case .currency: style = UNUM_CURRENCY
        case .currencyISOCode: style = UNUM_CURRENCY_ISO
        case .currencyPlural: style = UNUM_CURRENCY_PLURAL
        case .currencyAccounting: style = UNUM_CURRENCY_ACCOUNTING
        case .scientific: style = UNUM_SCIENTIFIC
        case .percent: style = UNUM_PERCENT
        case .spellOut: style = UNUM_SPELLOUT
        case .ordinal: style = UNUM_ORDINAL
        default: style = UNUM_DECIMAL
        }
        var status = U_ZERO_ERROR
        handle = swift_unum_open(style, nil, 0, settings.locale.identifier, nil, &status)!
        if settings.style == .none {
            apply(String(repeating: "#", count: 41) + "0")
            set(UNUM_MAX_INTEGER_DIGITS, 42)
        }
        if let positive = settings.positive { apply(positive) }
        if let negative = settings.negative, let positivePattern { apply(positivePattern + ";" + negative) }

        let context: UDisplayContext
        switch settings.context {
        case .beginningOfSentence: context = UDISPCTX_CAPITALIZATION_FOR_BEGINNING_OF_SENTENCE
        case .listItem: context = UDISPCTX_CAPITALIZATION_FOR_UI_LIST_OR_MENU
        case .standalone: context = UDISPCTX_CAPITALIZATION_FOR_STANDALONE
        case .middleOfSentence: context = UDISPCTX_CAPITALIZATION_FOR_MIDDLE_OF_SENTENCE
        default: context = UDISPCTX_CAPITALIZATION_NONE
        }
        status = U_ZERO_ERROR
        swift_unum_setContext(handle, context, &status)
        set(UNUM_LENIENT_PARSE, settings.isLenient ? 1 : 0)
        set(UNUM_PARSE_INT_ONLY, settings.allowsFloats ? 0 : 1)
        if settings.style == .ordinal || settings.style == .spellOut { return }

        if let code = settings.texts[Int(UNUM_CURRENCY_CODE.rawValue)], !code.isEmpty,
           settings.style != .currencyPlural {
            setText(UNUM_CURRENCY_CODE, code.uppercased())
        }
        for (key, value) in settings.symbols {
            guard let raw = UInt32(exactly: key), raw < UNUM_FORMAT_SYMBOL_COUNT.rawValue else { continue }
            let units = Array(value.utf16)
            status = U_ZERO_ERROR
            swift_unum_setSymbol(handle, UNumberFormatSymbol(raw), units, Int32(units.count), &status)
        }
        for key in [UNUM_POSITIVE_PREFIX, UNUM_POSITIVE_SUFFIX, UNUM_NEGATIVE_PREFIX, UNUM_NEGATIVE_SUFFIX,
                    UNUM_PADDING_CHARACTER] {
            if let value = settings.texts[Int(key.rawValue)] {
                setText(key, value)
            }
        }
        if validRounding {
            set(UNUM_ROUNDING_MODE, Int(settings.rounding))
            if increment > 0 {
                swift_unum_setDoubleAttribute(handle, UNUM_ROUNDING_INCREMENT, increment)
            }
        }
        if settings.padding <= NumberFormatter.PadPosition.afterSuffix.rawValue {
            set(UNUM_PADDING_POSITION, Int(settings.padding))
            if let width = settings[UNUM_FORMAT_WIDTH], width >= 0 { set(UNUM_FORMAT_WIDTH, width) }
        } else {
            set(UNUM_FORMAT_WIDTH, 0)
        }
        if settings[UNUM_GROUPING_USED] == 1 && swift_unum_getAttribute(handle, UNUM_GROUPING_SIZE) == 0 {
            set(UNUM_GROUPING_SIZE, 3)
        }
        for key in [UNUM_GROUPING_USED, UNUM_GROUPING_SIZE, UNUM_SECONDARY_GROUPING_SIZE,
                    UNUM_MINIMUM_GROUPING_DIGITS, UNUM_DECIMAL_ALWAYS_SHOWN,
                    UNUM_MIN_INTEGER_DIGITS, UNUM_MAX_INTEGER_DIGITS, UNUM_MIN_FRACTION_DIGITS,
                    UNUM_MAX_FRACTION_DIGITS, UNUM_MIN_SIGNIFICANT_DIGITS, UNUM_MAX_SIGNIFICANT_DIGITS,
                    UNUM_SIGNIFICANT_DIGITS_USED] {
            if let value = settings[key], value >= 0 { set(key, value) }
        }
        if settings.multiplier != nil { set(UNUM_MULTIPLIER, 1) }
    }

    deinit { swift_unum_close(handle) }

    private func set(_ key: UNumberFormatAttribute, _ value: Int) {
        if let input = Int32(exactly: value) { swift_unum_setAttribute(handle, key, input) }
    }

    private func setText(_ key: UNumberFormatTextAttribute, _ value: String) {
        let units = Array(value.utf16)
        var status = U_ZERO_ERROR
        swift_unum_setTextAttribute(handle, key, units, Int32(units.count), &status)
    }

    private func apply(_ pattern: String) {
        let units = Array(pattern.utf16)
        var status = U_ZERO_ERROR
        swift_unum_applyPattern(handle, 0, units, Int32(units.count), nil, &status)
    }

    private func read(_ fill: (UnsafeMutablePointer<UInt16>, Int32, inout UErrorCode) -> Int32) -> String? {
        var status = U_ZERO_ERROR
        var units = [UInt16](repeating: 0, count: 64)
        let capacity = Int32(units.count)
        var count = fill(&units, capacity, &status)
        if status == U_BUFFER_OVERFLOW_ERROR && count > capacity {
            status = U_ZERO_ERROR
            units = [UInt16](repeating: 0, count: Int(count))
            count = fill(&units, count, &status)
        }
        guard status.rawValue <= 0, count >= 0 else { return nil }
        return String(decoding: units.prefix(Int(count)), as: UTF16.self)
    }

    var multiplier: NSNumber? {
        if let explicit = settings.multiplier { return explicit.number }
        let factor = swift_unum_getAttribute(handle, UNUM_MULTIPLIER)
        return factor > 1 ? NSNumber(value: factor) : nil
    }

    var positivePattern: String? { settings.positive ?? patterns?.first.map(String.init) }
    var negativePattern: String? { settings.negative ?? patterns?.last.map(String.init) }

    private var patterns: [Substring]? {
        guard settings.style != .spellOut, settings.style != .ordinal else { return nil }
        return read { swift_unum_toPattern(handle, 0, $0, $1, &$2) }?.split(separator: ";")
    }

    func attribute(_ key: UNumberFormatAttribute) -> Int {
        if let value = settings[key] { return value }
        switch settings.style {
        case .currencyPlural, .ordinal, .spellOut: return 0
        default: return Int(swift_unum_getAttribute(handle, key))
        }
    }

    func symbol(_ key: UNumberFormatSymbol) -> String? {
        settings.symbols[Int(key.rawValue)] ?? read { swift_unum_getSymbol(handle, key, $0, $1, &$2) }
    }

    func text(_ key: UNumberFormatTextAttribute) -> String? {
        settings.texts[Int(key.rawValue)] ?? read { swift_unum_getTextAttribute(handle, key, $0, $1, &$2) }
    }

    func string(_ number: NSNumber) -> String? {
        guard validRounding else { return nil }
        var value = number.doubleValue
        if value == 0, let zero = settings.zeroSymbol { return zero }
        let scale = settings.multiplier?.number.doubleValue
        switch number.contents {
        case .integer(let n):
            // Integer inputs stay integral after scaling, including NSNumber's
            // truncation and saturation for products outside the signed range.
            let scaled = scale.map { NSNumber(value: value * $0).int64Value } ?? n
            return read { swift_unum_formatInt64(handle, scaled, $0, $1, nil, &$2) }
        case .unsigned(let n) where scale == nil:
            let digits = String(n)
            return read { swift_unum_formatDecimal(handle, digits, Int32(digits.utf8.count), $0, $1, nil, &$2) }
        default:
            if let scale { value *= scale }
        }
        if value.isInfinite {
            return value.sign == .minus ? settings.negativeInfinitySymbol : settings.positiveInfinitySymbol
        }
        return read { swift_unum_formatDouble(handle, value, $0, $1, nil, &$2) }
    }

    func parse(_ units: [UInt16], entire: Bool) -> (NSNumber, Int)? {
        guard !units.isEmpty, let length = Int32(exactly: units.count) else { return nil }
        let start = units.prefix(while: Self.space).count
        let text = String(decoding: units.dropFirst(start), as: UTF16.self)
        var position = Int32(start)
        var result: NSNumber
        if text == settings.positiveInfinitySymbol || text == settings.negativeInfinitySymbol {
            result = NSNumber(value: text == settings.positiveInfinitySymbol ? Double.infinity : -Double.infinity)
            position = length
        } else if text == settings.zeroSymbol {
            result = 0
            position = length
        } else {
            var status = U_ZERO_ERROR
            var value = swift_unum_parseDouble(handle, units, length, &position, &status)
            guard status.rawValue <= 0, position > start, value.isFinite else { return nil }
            if let scale = settings.multiplier {
                value /= scale.number.doubleValue
                guard value.isFinite else { return nil }
            }
            guard settings.allowsFloats || value == value.rounded(.towardZero) else { return nil }
            result = NSNumber(value: value)
            if value == value.rounded(.towardZero) {
                if settings.multiplier == nil {
                    var end = Int32(start)
                    status = U_ZERO_ERROR
                    let integer = swift_unum_parseInt64(handle, units, length, &end, &status)
                    if status.rawValue <= 0, end == position { result = NSNumber(value: integer) }
                } else if let integer = Int64(exactly: value) {
                    result = NSNumber(value: integer)
                }
            }
        }
        if entire && !units.dropFirst(Int(position)).allSatisfy(Self.space) { return nil }
        if let minimum = settings.minimum, result.compare(minimum.number) == .orderedAscending { return nil }
        if let maximum = settings.maximum, result.compare(maximum.number) == .orderedDescending { return nil }
        if settings.generatesDecimalNumbers {
            result = NSDecimalNumber(value: result.doubleValue)
        }
        return (result, Int(position))
    }

    private static func space(_ unit: UInt16) -> Bool {
        unit == 9 || Unicode.Scalar(unit)?.properties.generalCategory == .spaceSeparator
    }
}
