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
        // In these languages the short and brief inventories use ICU's root
        // labels, digits and list patterns instead of ICU's locale fallback.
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
            var fields: [String] = []
            for (index, amount) in clock.enumerated() {
                guard let field = number(amount.value, minimumDigits: pad || index > 0 ? 2 : 1, positional: true)
                else { return nil }
                fields.append(field)
            }
            var parts = calendar.compactMap { unitText($0, style: .abbreviated) }
            guard parts.count == calendar.count else { return nil }
            if parts.count > 1 {
                guard let labels = join(parts, style: .abbreviated) else { return nil }
                parts = [labels]
            }
            parts.append(fields.joined(separator: ":"))
            text = parts.joined(separator: " ")
        } else {
            let width = style == .positional ? .abbreviated : style
            let parts = amounts.compactMap { unitText($0, style: width) }
            guard parts.count == amounts.count, let joined = join(parts, style: width) else { return nil }
            text = joined
        }
        if style == .brief || style == .short {
            // The locale inventory records these styles without ICU's fallback-label isolates.
            text.removeAll { $0 == "\u{2068}" || $0 == "\u{2069}" }
        }
        return negative && amounts.contains(where: { $0.value != 0 }) ? "-" + text : text
    }

    private func number(_ value: Int, minimumDigits: Int = 1, positional: Bool = false, spellOut: Bool = false) -> String? {
        let formatter = NumberFormatter()
        formatter.locale = positional && locale.identifier == "en_US_POSIX" ? Locale(identifier: "en_US") : locale
        formatter.numberStyle = spellOut ? .spellOut : .decimal
        formatter.minimumIntegerDigits = minimumDigits
        formatter.usesGroupingSeparator = minimumDigits == 1 && (positional || locale.identifier != "en_US_POSIX")
        return formatter.string(from: NSNumber(value: value))
    }

    private func unitText(_ amount: DurationAmount, style: DateComponentsFormatter.UnitsStyle) -> String? {
        let unit = amount.unit
        let value = amount.value
        let width: String
        switch style {
        case .full, .spellOut: width = "full-name"
        case .short, .brief: width = "short"
        case .positional, .abbreviated: width = "narrow"
        @unknown default: width = "narrow"
        }
        let grouping = locale.identifier == "en_US_POSIX" ? " group-off" : ""
        let skeleton = "precision-integer measure-unit/duration-\(unit.identifier) unit-width-\(width)\(grouping)"
        let shortWidth = style == .brief || style == .short
        let identifier = shortWidth && usesRootDurationData ? localeIdentifier(withBase: "root") : locale.identifier
        guard var text = formatInteger(value, skeleton: skeleton, localeIdentifier: identifier) else { return nil }
        if shortWidth, let numberLocale = regionalNumberLocale, let range = decimalRange(in: text) {
            guard let number = formatInteger(value, skeleton: "precision-integer", localeIdentifier: numberLocale)
            else { return nil }
            text.replaceSubrange(range, with: number)
        }
        if style == .brief {
            text = briefText(text, for: amount)
        }
        if shortWidth, unit == .second, locale.language.languageCode?.identifier == "mr" {
            text.append(".")
        }
        if style == .spellOut, let digits = number(value), let words = number(value, spellOut: true),
           let range = text.range(of: digits) {
            text.replaceSubrange(range, with: words)
        }
        return text
    }

    private func formatInteger(_ value: Int, skeleton: String, localeIdentifier: String) -> String? {
        let codeUnits = Array(skeleton.utf16)
        var status = U_ZERO_ERROR
        guard let formatter = swift_unumf_openForSkeletonAndLocale(codeUnits, Int32(codeUnits.count), localeIdentifier, &status)
        else { return nil }
        defer { swift_unumf_close(formatter) }
        guard let result = swift_unumf_openResult(&status) else { return nil }
        defer { swift_unumf_closeResult(result) }
        swift_unumf_formatInt(formatter, Int64(value), result, &status)
        guard status.rawValue <= 0 else { return nil }
        return read { swift_unumf_resultToString(result, $0, $1, &$2) }
    }

    private func briefText(_ text: String, for amount: DurationAmount) -> String {
        if let compacts = DurationBriefSpacing.compacts(amount.unit, localeIdentifier: locale.identifier) {
            return compacts ? removingLabelSpaces(from: text) : text
        }
        if let narrow = unitText(amount, style: .abbreviated), let digits = number(amount.value) {
            let shortNumber = text.range(of: digits)
            let narrowNumber = narrow.range(of: digits)
            if shortNumber != nil, let narrowNumber {
                let narrowLabel = narrow[..<narrowNumber.lowerBound] + narrow[narrowNumber.upperBound...]
                if !narrowLabel.contains(where: { $0.isWhitespace }) {
                    return removingLabelSpaces(from: text)
                }
            } else if shortNumber == nil, narrowNumber == nil,
                      !narrow.contains(where: { $0.isWhitespace }) {
                return removingLabelSpaces(from: text)
            }
        }
        return text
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

    private func join(_ parts: [String], style: DateComponentsFormatter.UnitsStyle) -> String? {
        let width: UListFormatterWidth
        switch style {
        case .abbreviated, .brief: width = ULISTFMT_WIDTH_NARROW
        case .short: width = ULISTFMT_WIDTH_SHORT
        default: width = ULISTFMT_WIDTH_WIDE
        }
        let identifier: String
        if (style == .brief || style == .short) && usesRootDurationData {
            identifier = localeIdentifier(withBase: "root")
        } else if (style == .brief || style == .short) && localeBase == "sr_Cyrl_ME" {
            identifier = localeIdentifier(withBase: "sr_Latn_ME")
        } else {
            identifier = locale.identifier
        }
        var status = U_ZERO_ERROR
        guard let formatter = swift_ulistfmt_openForType(identifier, ULISTFMT_TYPE_UNITS, width, &status)
        else { return nil }
        defer { swift_ulistfmt_close(formatter) }

        let lengths = parts.map { Int32($0.utf16.count) }
        var offset = 0
        let storage = parts.flatMap { $0.utf16 }
        let joined: String? = storage.withUnsafeBufferPointer { buffer in
            let pointers: [UnsafePointer<UInt16>?] = lengths.map { length in
                defer { offset += Int(length) }
                return buffer.baseAddress?.advanced(by: offset)
            }
            return read { swift_ulistfmt_format(formatter, pointers, lengths, Int32(parts.count), $0, $1, &$2) }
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
