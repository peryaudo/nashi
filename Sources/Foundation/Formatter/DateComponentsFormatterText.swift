// SPDX-License-Identifier: Apache-2.0

import FoundationEssentials
internal import _FoundationICU

internal enum DurationUnit: Int, CaseIterable, Comparable {
    case year, month, week, day, hour, minute, second

    static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }

    var flag: NSCalendar.Unit {
        switch self {
        case .year: .year
        case .month: .month
        case .week: .weekOfMonth
        case .day: .day
        case .hour: .hour
        case .minute: .minute
        case .second: .second
        }
    }

    var component: Calendar.Component {
        switch self {
        case .year: .year
        case .month: .month
        case .week: .weekOfMonth
        case .day: .day
        case .hour: .hour
        case .minute: .minute
        case .second: .second
        }
    }

    var identifier: String {
        switch self {
        case .year: "year"
        case .month: "month"
        case .week: "week"
        case .day: "day"
        case .hour: "hour"
        case .minute: "minute"
        case .second: "second"
        }
    }
}

internal struct DurationAmount {
    let unit: DurationUnit
    let value: Int
}

internal struct DurationText {
    let locale: Locale
    let style: DateComponentsFormatter.UnitsStyle

    private var localeBase: Substring { locale.identifier.prefix(while: { $0 != "@" }) }

    private var usesRootDurationData: Bool {
        // These languages use ICU's root digits and list patterns.
        // Root also supplies unit labels if the Apple bundle has no pattern.
        switch locale.language.languageCode?.identifier {
        case "cst", "hch", "ht", "isc", "nez", "shp": true
        default: false
        }
    }

    private func localeIdentifier(withBase base: String) -> String {
        base + locale.identifier.dropFirst(localeBase.count)
    }

    private var regionalNumberLocale: String? {
        // The localized unit labels stay in the requested locale. These
        // variants use the grouping conventions of another regional locale.
        switch localeBase {
        case "ff_Latn_BF": localeIdentifier(withBase: "fr")
        case "ff_Latn_GH", "ff_Latn_GM", "ff_Latn_LR", "ff_Latn_NE", "ff_Latn_NG", "ff_Latn_SL":
            localeIdentifier(withBase: "root")
        case "fr_CH": localeIdentifier(withBase: "de_CH")
        case "kok_Deva_IN": localeIdentifier(withBase: "en_IN")
        default: nil
        }
    }

    func render(_ amounts: [DurationAmount], pad: Bool, negative: Bool) -> String? {
        let clock = amounts.filter { $0.unit >= .hour }
        let calendar = amounts.filter { $0.unit < .hour }
        let contiguous = clock.last.map { $0.unit.rawValue - clock[0].unit.rawValue + 1 == clock.count } ?? false
        let useClock = style == .positional && contiguous && (calendar.isEmpty || clock.count > 1)
        var text: String
        if useClock {
            var parts = calendar.compactMap { unitText($0, style: .abbreviated) }
            guard parts.count == calendar.count, let clockText = clockText(clock, pad: pad) else { return nil }
            if parts.count > 1 {
                guard let labels = join(parts, style: .abbreviated, beforeClock: true) else { return nil }
                parts = [labels]
            }
            parts.append(clockText)
            text = parts.joined(separator: " ")
        } else {
            let width = style == .positional ? .abbreviated : style
            var parts = amounts.compactMap { unitText($0, style: width) }
            guard parts.count == amounts.count else { return nil }
            if style == .spellOut {
                spellOutNumbers(in: &parts, amounts: amounts)
            }
            guard let joined = join(parts, style: width) else { return nil }
            text = joined
        }
        text.removeAll { $0 == "\u{2068}" || $0 == "\u{2069}" }
        return negative && amounts.contains(where: { $0.value != 0 }) ? "-" + text : text
    }

    private func clockText(_ amounts: [DurationAmount], pad: Bool) -> String? {
        if amounts.count == 1 {
            return number(amounts[0].value, minimumDigits: pad ? 2 : 1, positional: true)
        }
        let key = amounts.count == 3 ? "hms" : (amounts[0].unit == .hour ? "hm" : "ms")
        guard let pattern = clockPattern(key) else { return nil }
        var text = ""
        var index = pattern.startIndex
        var field = 0
        while index < pattern.endIndex {
            let character = pattern[index]
            guard "hHms".contains(character) else {
                text.append(character)
                pattern.formIndex(after: &index)
                continue
            }
            let width = pattern[index...].prefix(while: { $0 == character }).count
            guard field < amounts.count,
                  let digits = number(amounts[field].value, minimumDigits: max(pad ? 2 : 1, width), positional: true)
            else { return nil }
            text += digits
            field += 1
            pattern.formIndex(&index, offsetBy: width)
        }
        return field == amounts.count ? text : nil
    }

    private func clockPattern(_ key: String) -> String? {
        if let pattern = AppleICULocaleData.durationClockPattern(locale: locale.identifier, key: key) {
            return pattern
        }
        // Use the unit-data package of the ICU linked to Foundation.
        let package = "icudt\(U_ICU_VERSION_SHORT)l-unit"
        var identifier = localeBase
        while !identifier.isEmpty {
            if let pattern = clockPattern(key, package: package, locale: String(identifier)) {
                return pattern
            }
            guard let separator = identifier.lastIndex(of: "_") else { break }
            identifier = identifier[..<separator]
        }
        return clockPattern(key, package: package, locale: "root")
    }

    private func clockPattern(_ key: String, package: String, locale: String) -> String? {
        var status = U_ZERO_ERROR
        guard let bundle = swift_ures_open(package, locale, &status) else { return nil }
        defer { swift_ures_close(bundle) }
        guard let table = swift_ures_getByKey(bundle, "durationUnits", nil, &status) else { return nil }
        defer { swift_ures_close(table) }
        var length: Int32 = 0
        guard let pattern = swift_ures_getStringByKey(table, key, &length, &status),
              status.rawValue <= 0 else { return nil }
        return String(decoding: UnsafeBufferPointer(start: pattern, count: Int(length)), as: UTF16.self)
    }

    private func number(_ value: Int, minimumDigits: Int = 1, positional: Bool = false) -> String? {
        let formatter = NumberFormatter()
        formatter.locale = positional && locale.identifier == "en_US_POSIX" ? Locale(identifier: "en_US") : locale
        formatter.numberStyle = .decimal
        formatter.minimumIntegerDigits = minimumDigits
        formatter.usesGroupingSeparator = minimumDigits == 1 && (positional || locale.identifier != "en_US_POSIX")
        return formatter.string(from: NSNumber(value: value))
    }

    private func spellOutNumbers(in parts: inout [String], amounts: [DurationAmount]) {
        let rules = AppleICULocaleData.spelloutRules(locale: locale.identifier)
        // Both Shilha scripts fall back to English number words.
        let identifier = rules == nil && locale.language.languageCode?.identifier == "shi" ? "en" : locale.identifier
        let pattern = rules.map { Array($0.utf16) } ?? []
        var status = U_ZERO_ERROR
        guard let formatter = pattern.withUnsafeBufferPointer({
            swift_unum_open(rules == nil ? UNUM_SPELLOUT : UNUM_PATTERN_RULEBASED,
                            $0.baseAddress, Int32($0.count), identifier, nil, &status)
        }) else { return }
        defer { swift_unum_close(formatter) }
        guard status.rawValue <= 0 else { return }
        for index in parts.indices {
            if let range = decimalRange(in: parts[index]),
               let words = read({ swift_unum_formatInt64(formatter, Int64(amounts[index].value), $0, $1, nil, &$2) }) {
                parts[index].replaceSubrange(range, with: words)
            }
        }
    }

    private func unitText(_ amount: DurationAmount, style: DateComponentsFormatter.UnitsStyle) -> String? {
        let width: AppleICULocaleData.Width
        switch style {
        case .full, .spellOut: width = .long
        case .short, .brief: width = .short
        case .positional, .abbreviated:
            let usesItalianShortLabel = locale.language.languageCode?.identifier == "it" && amount.unit != .day
            width = usesItalianShortLabel ? .short : .narrow
        @unknown default: width = .narrow
        }
        let identifier = usesRootDurationData ? localeIdentifier(withBase: "root") : locale.identifier
        let grouping = locale.identifier == "en_US_POSIX" ? " group-off" : ""
        let numberLocale = width == .short && (style == .short || style == .brief)
            ? regionalNumberLocale ?? identifier : identifier
        guard let (digits, plural) = formattedNumber(amount.value, grouping: grouping, locale: identifier)
        else { return nil }
        let displayNumber: String
        if numberLocale == identifier {
            displayNumber = digits
        } else {
            guard let regionalDigits = formatInteger(amount.value, skeleton: "precision-integer",
                                                     localeIdentifier: numberLocale) else { return nil }
            displayNumber = regionalDigits
        }

        func label(_ width: AppleICULocaleData.Width, number: String) -> String? {
            let unit = amount.unit.identifier
            func pattern(_ category: String) -> String? {
                AppleICULocaleData.unitPattern(locale: locale.identifier, width: width, category: "duration",
                                               unit: unit, plural: category)
            }
            if let pattern = pattern(plural) ?? pattern("other") {
                return pattern.replacingOccurrences(of: "{0}", with: number)
            }
            let icuWidth: String
            switch width {
            case .long: icuWidth = "full-name"
            case .short: icuWidth = "short"
            case .narrow: icuWidth = "narrow"
            }
            let skeleton = "precision-integer measure-unit/duration-\(unit) unit-width-\(icuWidth)\(grouping)"
            guard var text = formatInteger(amount.value, skeleton: skeleton, localeIdentifier: identifier)
            else { return nil }
            if number != digits, let range = decimalRange(in: text) {
                text.replaceSubrange(range, with: number)
            }
            return text
        }

        guard let text = label(width, number: displayNumber) else { return nil }
        if style == .brief, let narrow = label(.narrow, number: digits),
           usesCompactUnitPattern(narrow, shortText: text) {
            return removingLabelSpaces(from: text)
        }
        return text
    }

    private func formattedNumber(_ value: Int, grouping: String, locale: String) -> (String, String)? {
        withFormattedInteger(value, skeleton: "precision-integer" + grouping, locale: locale) { result in
            var status = U_ZERO_ERROR
            guard let rules = swift_uplrules_open(locale, &status) else { return nil }
            defer { swift_uplrules_close(rules) }
            guard status.rawValue <= 0,
                  let plural = read({ swift_uplrules_selectFormatted(rules, result, $0, $1, &$2) }),
                  let digits = read({ swift_unumf_resultToString(result, $0, $1, &$2) })
            else { return nil }
            return (digits, plural)
        }
    }

    private func formatInteger(_ value: Int, skeleton: String, localeIdentifier: String) -> String? {
        withFormattedInteger(value, skeleton: skeleton, locale: localeIdentifier) { result in
            read { swift_unumf_resultToString(result, $0, $1, &$2) }
        }
    }

    private func withFormattedInteger<T>(_ value: Int, skeleton: String, locale: String,
                                         _ body: (OpaquePointer) -> T?) -> T? {
        let codeUnits = Array(skeleton.utf16)
        var status = U_ZERO_ERROR
        guard let formatter = swift_unumf_openForSkeletonAndLocale(codeUnits, Int32(codeUnits.count), locale, &status)
        else { return nil }
        defer { swift_unumf_close(formatter) }
        guard let result = swift_unumf_openResult(&status) else { return nil }
        defer { swift_unumf_closeResult(result) }
        swift_unumf_formatInt(formatter, Int64(value), result, &status)
        guard status.rawValue <= 0 else { return nil }
        return body(result)
    }

    private func usesCompactUnitPattern(_ narrow: String, shortText: String) -> Bool {
        switch (decimalRange(in: narrow), decimalRange(in: shortText)) {
        case let (.some(number), .some):
            return !narrow[..<number.lowerBound].contains(where: \.isWhitespace)
                && !narrow[number.upperBound...].contains(where: \.isWhitespace)
        case (.none, .none):
            return !narrow.contains(where: \.isWhitespace)
        default:
            return false
        }
    }

    private func decimalRange(in text: String) -> Range<String.Index>? {
        let isDecimalDigit: (Character) -> Bool = { character in
            character.unicodeScalars.contains { $0.properties.numericType == .decimal }
        }
        guard let first = text.firstIndex(where: isDecimalDigit),
              let last = text.lastIndex(where: isDecimalDigit) else { return nil }
        return first..<text.index(after: last)
    }

    private func removingLabelSpaces(from text: String) -> String {
        guard let range = decimalRange(in: text) else { return String(text.filter { $0 != " " }) }
        let prefix = text[..<range.lowerBound].filter { $0 != " " }
        let suffix = text[range.upperBound...].filter { $0 != " " }
        return prefix + text[range] + suffix
    }

    private func join(_ parts: [String], style: DateComponentsFormatter.UnitsStyle,
                      beforeClock: Bool = false) -> String? {
        // A pair before a clock uses the multi-item list's final separator.
        let usesFinalSeparator = beforeClock && parts.count == 2
        let fields = usesFinalSeparator ? ["\u{FFFC}"] + parts : parts
        let width: UListFormatterWidth
        switch style {
        case .abbreviated, .brief: width = ULISTFMT_WIDTH_NARROW
        case .short: width = ULISTFMT_WIDTH_SHORT
        default: width = ULISTFMT_WIDTH_WIDE
        }
        let identifier: String
        if usesRootDurationData {
            identifier = localeIdentifier(withBase: "root")
        } else if localeBase == "sr_Cyrl_ME" {
            identifier = localeIdentifier(withBase: "sr_Latn_ME")
        } else {
            identifier = locale.identifier
        }
        var status = U_ZERO_ERROR
        guard let formatter = swift_ulistfmt_openForType(identifier, ULISTFMT_TYPE_UNITS, width, &status)
        else { return nil }
        defer { swift_ulistfmt_close(formatter) }

        let lengths = fields.map { Int32($0.utf16.count) }
        var offset = 0
        let storage = fields.flatMap { $0.utf16 }
        let joined: String? = storage.withUnsafeBufferPointer { buffer in
            let pointers: [UnsafePointer<UInt16>?] = lengths.map { length in
                defer { offset += Int(length) }
                return buffer.baseAddress?.advanced(by: offset)
            }
            if usesFinalSeparator {
                return formatListSuffix(formatter, pointers: pointers, lengths: lengths)
            }
            return read { swift_ulistfmt_format(formatter, pointers, lengths, Int32(fields.count), $0, $1, &$2) }
        }
        // U38 and U40 record the Hebrew duration conjunction by style and list length.
        guard let joined, let last = parts.last,
              locale.language.languageCode?.identifier == "he",
              parts.count == 2 || style == .abbreviated || style == .short || style == .brief
        else { return joined }
        let ending = " ו-" + last
        guard joined.hasSuffix(ending) else { return joined }
        return joined.dropLast(ending.count) + " ו" + last
    }

    private func formatListSuffix(_ formatter: OpaquePointer, pointers: [UnsafePointer<UInt16>?],
                                  lengths: [Int32]) -> String? {
        var status = U_ZERO_ERROR
        guard let result = swift_ulistfmt_openResult(&status) else { return nil }
        defer { swift_ulistfmt_closeResult(result) }
        swift_ulistfmt_formatStringsToResult(formatter, pointers, lengths, Int32(pointers.count), result, &status)
        guard let value = swift_ulistfmt_resultAsValue(result, &status),
              let position = swift_ucfpos_open(&status) else { return nil }
        defer { swift_ucfpos_close(position) }
        swift_ucfpos_constrainField(position, Int32(UFIELD_CATEGORY_LIST_SPAN.rawValue), 1, &status)
        guard swift_ufmtval_nextPosition(value, position, &status) != 0 else { return nil }
        var start: Int32 = 0
        var limit: Int32 = 0
        swift_ucfpos_getIndexes(position, &start, &limit, &status)
        var length: Int32 = 0
        guard let units = swift_ufmtval_getString(value, &length, &status),
              status.rawValue <= 0, start >= 0, start <= limit, limit <= length else { return nil }
        return String(decoding: UnsafeBufferPointer(start: units + Int(start), count: Int(length - start)), as: UTF16.self)
    }

    private func read(_ fill: (UnsafeMutablePointer<UInt16>?, Int32, inout UErrorCode) -> Int32) -> String? {
        var status = U_ZERO_ERROR
        let length = fill(nil, 0, &status)
        guard length >= 0, status == U_BUFFER_OVERFLOW_ERROR || status.rawValue <= 0 else { return nil }
        status = U_ZERO_ERROR
        var buffer = [UInt16](repeating: 0, count: Int(length) + 1)
        let written = fill(&buffer, length + 1, &status)
        guard status.rawValue <= 0, written == length else { return nil }
        return String(decoding: buffer.prefix(Int(written)), as: UTF16.self)
    }
}
