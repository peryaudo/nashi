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
    private var patternMultiplier: Int32 = 1
    private static let parseCapacity: Int32 = 1024  // CFNumberFormatterGetValueFromString

    private let usesPattern: Bool

    init(_ settings: NumberSettings) {
        self.settings = settings
        let increment = settings.increment?.number.doubleValue ?? 0
        validRounding = settings.rounding <= NumberFormatter.RoundingMode.halfUp.rawValue
            && (increment <= 0 || increment.isFinite)
        let style: UNumberFormatStyle
        // The raw styles from decimal through duration share ICU's numbering
        // (NumberFormatter.md, Oracle answers). The currency variants diverge.
        switch settings.styleValue {
        case UInt(UNUM_DECIMAL.rawValue)...UInt(UNUM_DURATION.rawValue):
            style = UNumberFormatStyle(UInt32(settings.styleValue))
        case NumberFormatter.Style.currencyISOCode.rawValue: style = UNUM_CURRENCY_ISO
        case NumberFormatter.Style.currencyPlural.rawValue: style = UNUM_CURRENCY_PLURAL
        case NumberFormatter.Style.currencyAccounting.rawValue: style = UNUM_CURRENCY_ACCOUNTING
        default: style = UNUM_DECIMAL
        }
        // CFNumberFormatterSetFormat treats plural currencies like rule-based styles.
        usesPattern = style != UNUM_CURRENCY_PLURAL && style != UNUM_SPELLOUT
            && style != UNUM_ORDINAL && style != UNUM_DURATION
        var status = U_ZERO_ERROR
        handle = swift_unum_open(style, nil, 0, settings.locale.identifier, nil, &status)!
        if settings.style == .none {
            apply(String(repeating: "#", count: 41) + "0")
            set(UNUM_MAX_INTEGER_DIGITS, 42)
        }
        if usesPattern {
            configureDigits(settings.beforePattern)
            if let positive = settings.positive { apply(positive) }
            if let negative = settings.negative, let positivePattern { apply(positivePattern + ";" + negative) }
            // CFNumberFormatterCreate and CFNumberFormatterSetFormat move
            // scaling outside ICU, including for percent and per mille.
            patternMultiplier = swift_unum_getAttribute(handle, UNUM_MULTIPLIER)
            if patternMultiplier != 1 { set(UNUM_MULTIPLIER, 1) }
        }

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
        guard usesPattern else { return }

        if let code = settings.texts[Int(UNUM_CURRENCY_CODE.rawValue)], !code.isEmpty {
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
        configureDigits(settings.attributes)
    }

    private func configureDigits(_ attributes: [Int: Int]) {
        guard !attributes.isEmpty else { return }
        if attributes[Int(UNUM_GROUPING_USED.rawValue)] == 1 && swift_unum_getAttribute(handle, UNUM_GROUPING_SIZE) == 0 {
            set(UNUM_GROUPING_SIZE, 3)
        }
        for key in [UNUM_GROUPING_USED, UNUM_GROUPING_SIZE, UNUM_SECONDARY_GROUPING_SIZE,
                    UNUM_MINIMUM_GROUPING_DIGITS, UNUM_DECIMAL_ALWAYS_SHOWN,
                    UNUM_MIN_INTEGER_DIGITS, UNUM_MAX_INTEGER_DIGITS, UNUM_MIN_FRACTION_DIGITS,
                    UNUM_MAX_FRACTION_DIGITS, UNUM_MIN_SIGNIFICANT_DIGITS, UNUM_MAX_SIGNIFICANT_DIGITS,
                    UNUM_SIGNIFICANT_DIGITS_USED] {
            if let value = attributes[Int(key.rawValue)], value >= 0 { set(key, value) }
        }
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
        return patternMultiplier == 1 ? nil : NSNumber(value: patternMultiplier)
    }

    private var scale: Double {
        guard usesPattern else { return 1 }
        return settings.multiplier?.number.doubleValue ?? Double(patternMultiplier)
    }

    // CFNumberFormatter.c GET_MULTIPLIER compares the signed fraction
    // with FLT_EPSILON on output only.
    private var outputScale: Double {
        let factor = scale
        let fraction = factor - factor.rounded(.towardZero)
        return fraction < Double(Float.ulpOfOne) ? factor.rounded(.down) : factor
    }

    var positivePattern: String? { settings.positive ?? patterns?.first.map(String.init) }
    var negativePattern: String? { settings.negative ?? patterns?.last.map(String.init) }

    private var patterns: [Substring]? {
        guard usesPattern else { return nil }
        return read { swift_unum_toPattern(handle, 0, $0, $1, &$2) }?.split(separator: ";")
    }

    func attribute(_ key: UNumberFormatAttribute) -> Int {
        if let value = settings[key] { return value }
        return usesPattern ? Int(swift_unum_getAttribute(handle, key)) : 0
    }

    func symbol(_ key: UNumberFormatSymbol) -> String? {
        if let value = settings.symbols[Int(key.rawValue)] { return value }
        guard usesPattern else { return nil }
        return read { swift_unum_getSymbol(handle, key, $0, $1, &$2) }
    }

    func text(_ key: UNumberFormatTextAttribute) -> String? {
        if let value = settings.texts[Int(key.rawValue)] { return value }
        guard usesPattern else { return nil }
        return read { swift_unum_getTextAttribute(handle, key, $0, $1, &$2) }
    }

    func string(_ number: NSNumber) -> String? {
        guard !usesPattern || validRounding else { return nil }
        var value = number.doubleValue
        if usesPattern, value.isNaN { return symbol(UNUM_NAN_SYMBOL) }
        if value.isInfinite {
            return value.sign == .minus ? settings.negativeInfinitySymbol : settings.positiveInfinitySymbol
        }
        if usesPattern, value == 0, let zero = settings.zeroSymbol { return zero }
        let factor = outputScale
        if let decimal = number as? NSDecimalNumber,
           let product = scaledDecimal(decimal.decimalValue, by: factor) {
            return formatDecimal(product.description)
        }
        switch number.contents {
        case .integer(let n):
            // Integer inputs stay integral after scaling, including NSNumber's
            // truncation and saturation for products outside the signed range.
            let scaled = factor == 1 ? n : NSNumber(value: value * factor).int64Value
            return read { swift_unum_formatInt64(handle, scaled, $0, $1, nil, &$2) }
        case .unsigned(let n):
            // NSNumber stores values above Int64.max in the wider signed domain.
            if factor == 1 { return formatDecimal(String(n)) }
            let product = value * factor
            if product.isNaN { return formatDecimal("0") }
            let integer = Int128(exactly: product.rounded(.towardZero))
                ?? (product.sign == .minus ? .min : .max)
            return formatDecimal(String(integer))
        case .float:
            value = Double(Float(value * factor))
        default:
            value *= factor
        }
        // ICU formats nonfinite products with the pattern. A NaN has no sign.
        if value.isNaN { value = .nan }
        return read { swift_unum_formatDouble(handle, value, $0, $1, nil, &$2) }
    }

    private func scaledDecimal(_ value: Decimal, by factor: Double) -> Decimal? {
        var product = value
        if factor != 1 {
            guard factor.isFinite, let scale = Decimal(string: String(factor)) else { return nil }
            product *= scale
        }
        guard product.isFinite else { return nil }
        switch settings.style {
        case .currency, .currencyISOCode, .currencyAccounting, .currencyPlural:
            return product
        case .decimal, .percent:
            // Use fixed point when Decimal can resolve the requested places.
            // See NumberFormatter.md, "Not probed on the target".
            let places = swift_unum_getAttribute(handle, UNUM_MAX_FRACTION_DIGITS)
            return product.ulp.exponent <= -Int(places) ? product : nil
        default:
            return nil
        }
    }

    private func formatDecimal(_ digits: String) -> String? {
        read { swift_unum_formatDecimal(handle, digits, Int32(digits.utf8.count), $0, $1, nil, &$2) }
    }

    func parse(_ input: [UInt16], entire: Bool) -> (NSNumber, Int)? {
        let compressed = settings.isLenient ? Self.compress(input) : nil
        let units = compressed?.units ?? input
        guard !units.isEmpty, let length = Int32(exactly: units.count) else { return nil }
        let start = units.prefix(while: Self.space).count
        let end = units.lastIndex(where: { !Self.space($0) }).map { $0 + 1 } ?? 0
        guard end > start else { return nil }
        let text = String(decoding: units[start..<end], as: UTF16.self)
        var position = Int32(start)
        var result: NSNumber
        if text == settings.positiveInfinitySymbol || text == settings.negativeInfinitySymbol {
            result = NSNumber(value: text == settings.positiveInfinitySymbol ? Double.infinity : -Double.infinity)
            position = Int32(end)
        } else if usesPattern, let zero = settings.zeroSymbol,
                  text == (settings.isLenient ? Self.normalized(zero) : zero) {
            result = 0
            position = Int32(end)
        } else {
            guard let number = parseNumber(units, length: length, position: &position) else { return nil }
            result = number
        }
        if entire && !units.dropFirst(Int(position)).allSatisfy(Self.space) { return nil }
        if let minimum = settings.minimum, result.compare(minimum.number) == .orderedAscending { return nil }
        if let maximum = settings.maximum, result.compare(maximum.number) == .orderedDescending { return nil }
        if settings.generatesDecimalNumbers {
            if case .integer(let integer) = result.contents {
                result = NSDecimalNumber(value: integer)
            } else {
                result = NSDecimalNumber(value: result.doubleValue)
            }
        }
        let used = Int(position)
        return (result, compressed?.ends[used - 1] ?? used)
    }

    // CFNumberFormatterCreateNumberFromString tries an integer parse first.
    // A decimal point can disappear from ICU's normalized decimal text.
    private func parseNumber(_ units: [UInt16], length: Int32, position: inout Int32) -> NSNumber? {
        let start = position
        let factor = scale
        if let text = decimalText(units, length: length, position: &position, integerOnly: true),
           position == length || !settings.allowsFloats,
           let integer = Int64(text), let quotient = exactQuotient(integer, by: factor) {
            return NSNumber(value: quotient)
        }
        guard settings.allowsFloats else { return nil }
        position = start
        guard let text = decimalText(units, length: length, position: &position, integerOnly: false),
              let value = Double(text), value.isNormal || Int64(text) == 0 else { return nil }
        let scaled = value / factor
        return scaled.isFinite ? NSNumber(value: scaled) : nil
    }

    // Clear the binary denominator of a fractional multiplier before division.
    // For magnitude >= 1 this takes at most Double.significandBitCount shifts.
    private func exactQuotient(_ value: Int64, by factor: Double) -> Int64? {
        guard usesPattern, multiplier != nil else { return value }
        guard abs(factor) >= 1, abs(factor) <= Double(value.magnitude) else { return nil }
        var numerator = factor
        var denominator: Int64 = 1
        while numerator != numerator.rounded() {
            numerator *= 2
            denominator *= 2
        }
        // Exact division stays in signed 64-bit arithmetic even on overflow
        // (NumberFormatter.md, Core Foundation scaling and decimal parsing).
        guard let divisor = Int64(exactly: numerator),
              value.remainderReportingOverflow(dividingBy: divisor).partialValue == 0 else { return nil }
        return value.dividedReportingOverflow(by: divisor).partialValue * denominator
    }

    private func decimalText(_ units: [UInt16], length: Int32, position: inout Int32,
                             integerOnly: Bool) -> String? {
        set(UNUM_PARSE_INT_ONLY, integerOnly ? 1 : 0)
        let start = position
        var status = U_ZERO_ERROR
        let capacity = Self.parseCapacity
        let limit = start + min(capacity, length - start)
        var digits = [CChar](repeating: 0, count: Int(capacity) + 1)
        let count = swift_unum_parseDecimal(handle, units, limit, &position, &digits, capacity, &status)
        guard status.rawValue <= 0, position > start, count > 0, count <= capacity else { return nil }
        return digits.withUnsafeBufferPointer { String(cString: $0.baseAddress!) }
    }

    private static func normalized(_ text: String) -> String {
        String(decoding: compress(Array(text.utf16)).units, as: UTF16.self)
    }

    // Keep the original UTF-16 ends for getObjectValue after lenient
    // whitespace normalization (CFNumberFormatter.c).
    private static func compress(_ input: [UInt16]) -> (units: [UInt16], ends: [Int]) {
        var units: [UInt16] = []
        var ends: [Int] = []
        for (index, unit) in input.enumerated() {
            if space(unit) {
                guard let previous = units.last.flatMap(Unicode.Scalar.init), index + 1 < input.count,
                      let next = Unicode.Scalar(input[index + 1]) else { continue }
                let letters = previous.properties.isAlphabetic && next.properties.isAlphabetic
                let digits = previous.properties.generalCategory == .decimalNumber
                    && next.properties.generalCategory == .decimalNumber
                guard letters || digits else { continue }
                units.append(32)
            } else {
                units.append(unit)
            }
            ends.append(index + 1)
        }
        return (units, ends)
    }

    private static func space(_ unit: UInt16) -> Bool {
        unit == 9 || Unicode.Scalar(unit)?.properties.generalCategory == .spaceSeparator
    }
}
