// SPDX-License-Identifier: Apache-2.0

import FoundationEssentials
internal import _FoundationICU
internal import Synchronization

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
            let words = style == .spellOut ? spelledNumbers(amounts) : nil
            let parts = amounts.enumerated().compactMap { index, amount in
                unitText(amount, style: width, spelledNumber: words?[index])
            }
            guard parts.count == amounts.count else { return nil }
            guard let joined = join(parts, style: width) else { return nil }
            text = joined
        }
        text.removeAll { $0 == "\u{2068}" || $0 == "\u{2069}" }
        return negative && amounts.contains(where: { $0.value != 0 }) ? "-" + text : text
    }

    private func clockText(_ amounts: [DurationAmount], pad: Bool) -> String? {
        if amounts.count == 1 {
            return number(amounts[0].value, minimumDigits: pad ? 2 : 1)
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
                  let digits = number(amounts[field].value, minimumDigits: max(pad ? 2 : 1, width))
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

    private func number(_ value: Int, minimumDigits: Int) -> String? {
        localeInteger(value, clockWidth: minimumDigits)
    }

    private func spelledNumbers(_ amounts: [DurationAmount]) -> [String?]? {
        // The spell-out locale has its own script fallback, independent of
        // the locale used for unit labels and decimal symbols.
        let languageScript = localeBase.split(whereSeparator: { $0 == "_" || $0 == "-" })
            .prefix(2).joined(separator: "_")
        let ruleLocale: String
        switch languageScript {
        case "az_Cyrl", "bs_Cyrl", "ff_Adlm", "ms_Arab", "pa_Arab":
            return nil
        case "hi_Latn", "pa_Aran", "ur_Arab":
            ruleLocale = "en"
        default:
            ruleLocale = locale.identifier
        }
        return Self.spellers.withLock { spellers -> [String?]? in
            guard let formatter = spellers[ruleLocale]?.formatter ?? Self.openSpeller(ruleLocale) else { return nil }
            spellers[ruleLocale] = Speller(formatter: formatter)
            return amounts.map { amount in
                read { swift_unum_formatInt64(formatter, Int64(amount.value), $0, $1, nil, &$2) }
            }
        }
    }

    // Parsing a locale's rules costs far more than formatting with them, so one formatter per
    // locale is kept and used under the lock.
    private struct Speller: @unchecked Sendable {
        let formatter: UnsafeMutablePointer<UNumberFormat?>
    }

    private static let spellers = Mutex<[String: Speller]>([:])

    private static func openSpeller(_ ruleLocale: String) -> UnsafeMutablePointer<UNumberFormat?>? {
        let rules = AppleICULocaleData.spelloutRules(locale: ruleLocale)
        let pattern = rules.map { Array($0.utf16) } ?? []
        var status = U_ZERO_ERROR
        guard let formatter = pattern.withUnsafeBufferPointer({
            swift_unum_open(rules == nil ? UNUM_SPELLOUT : UNUM_PATTERN_RULEBASED,
                            $0.baseAddress, Int32($0.count), ruleLocale, nil, &status)
        }) else { return nil }
        guard status.rawValue <= 0 else {
            swift_unum_close(formatter)
            return nil
        }
        return formatter
    }

    private func unitText(_ amount: DurationAmount, style: DateComponentsFormatter.UnitsStyle,
                          spelledNumber: String? = nil) -> String? {
        let width: AppleICULocaleData.Width
        switch style {
        case .full, .spellOut: width = .long
        case .short, .brief: width = .short
        case .positional, .abbreviated: width = .narrow
        @unknown default: width = .narrow
        }
        guard let (digits, plural) = formattedNumber(amount.value) else { return nil }

        func label(_ width: AppleICULocaleData.Width) -> String? {
            let unit = amount.unit.identifier
            func pattern(_ category: String) -> String? {
                AppleICULocaleData.unitPattern(locale: locale.identifier, width: width, category: "duration",
                                               unit: unit, plural: category)
            }
            if let pattern = pattern(plural) ?? pattern("other") {
                let adjusted = style == .brief && compactsBriefLabel(amount.unit)
                    ? pattern.replacingOccurrences(of: " ", with: "") : pattern
                return adjusted.replacingOccurrences(of: "{0}", with: spelledNumber ?? digits)
            }
            let icuWidth: String
            switch width {
            case .long: icuWidth = "full-name"
            case .short: icuWidth = "short"
            case .narrow: icuWidth = "narrow"
            }
            let skeleton = "precision-integer measure-unit/duration-\(unit) unit-width-\(icuWidth)"
            guard var text = formatInteger(amount.value, skeleton: skeleton) else { return nil }
            if let spelledNumber, let range = decimalRange(in: text) {
                text.replaceSubrange(range, with: spelledNumber)
            }
            return style == .brief && compactsBriefLabel(amount.unit) ? removingLabelSpaces(from: text) : text
        }

        return label(width)
    }

    private func formattedNumber(_ value: Int) -> (String, String)? {
        withFormattedInteger(value, skeleton: "precision-integer") { result in
            var status = U_ZERO_ERROR
            guard let rules = swift_uplrules_open(locale.identifier, &status) else { return nil }
            defer { swift_uplrules_close(rules) }
            guard status.rawValue <= 0,
                  let plural = read({ swift_uplrules_selectFormatted(rules, result, $0, $1, &$2) }),
                  let digits = localeInteger(value)
            else { return nil }
            return (digits, plural)
        }
    }

    // The decimal pattern and symbols come from the same Apple locale data
    // as the labels. ICU supplies the digits for the selected numbering system.
    private func localeInteger(_ value: Int, clockWidth: Int? = nil) -> String? {
        let explicit = locale.identifier.split(separator: "@").dropFirst().first?
            .split(separator: ";").first(where: { $0.hasPrefix("numbers=") })?
            .dropFirst("numbers=".count)
        let system = explicit.map(String.init)
            ?? AppleICULocaleData.localeString(locale: locale.identifier, path: "NumberElements/default")
            ?? "latn"
        let base = "NumberElements/\(system)"
        func resource(_ path: String) -> String? {
            AppleICULocaleData.regionalNumberString(locale: locale.identifier, path: "\(base)/\(path)")
        }
        let pattern = resource("patterns/decimalFormat")
            ?? AppleICULocaleData.regionalNumberString(locale: locale.identifier, path: "NumberElements/latn/patterns/decimalFormat")
        let units = Array((pattern ?? "").utf16)
        var status = U_ZERO_ERROR
        guard let formatter = swift_unum_open(pattern == nil ? UNUM_DECIMAL : UNUM_PATTERN_DECIMAL, units, Int32(units.count),
                                              "\(localeBase)@numbers=\(system)", nil, &status) else { return nil }
        defer { swift_unum_close(formatter) }
        guard status.rawValue <= 0 else { return nil }
        if let group = resource("symbols/group") {
            let symbols = Array(group.utf16)
            swift_unum_setSymbol(formatter, UNUM_GROUPING_SEPARATOR_SYMBOL, symbols, Int32(symbols.count), &status)
        }
        if let clockWidth {
            swift_unum_setAttribute(formatter, UNUM_MIN_INTEGER_DIGITS, Int32(clockWidth))
            swift_unum_setAttribute(formatter, UNUM_GROUPING_USED, clockWidth == 1 ? 1 : 0)
            if swift_unum_getAttribute(formatter, UNUM_GROUPING_SIZE) == 0 {
                swift_unum_setAttribute(formatter, UNUM_GROUPING_SIZE, 3)
            }
        }
        if let minimum = AppleICULocaleData.localeString(locale: locale.identifier, path: "NumberElements/minimumGroupingDigits"),
           let count = Int32(minimum) {
            swift_unum_setAttribute(formatter, UNUM_MINIMUM_GROUPING_DIGITS, count)
        }
        swift_unum_setAttribute(formatter, UNUM_MAX_FRACTION_DIGITS, 0)
        return read { swift_unum_formatInt64(formatter, Int64(value), $0, $1, nil, &$2) }
    }

    private func formatInteger(_ value: Int, skeleton: String) -> String? {
        withFormattedInteger(value, skeleton: skeleton) { result in
            read { swift_unumf_resultToString(result, $0, $1, &$2) }
        }
    }

    private func withFormattedInteger<T>(_ value: Int, skeleton: String,
                                         _ body: (OpaquePointer) -> T?) -> T? {
        let codeUnits = Array(skeleton.utf16)
        var status = U_ZERO_ERROR
        guard let formatter = swift_unumf_openForSkeletonAndLocale(codeUnits, Int32(codeUnits.count), locale.identifier, &status)
        else { return nil }
        defer { swift_unumf_close(formatter) }
        guard let result = swift_unumf_openResult(&status) else { return nil }
        defer { swift_unumf_closeResult(result) }
        swift_unumf_formatInt(formatter, Int64(value), result, &status)
        guard status.rawValue <= 0 else { return nil }
        return body(result)
    }

    // Brief uses short ICU patterns with the locale/unit spacing rule observed
    // in the paired inventories (docs/spec/Foundation/DateComponentsFormatter.md).
    private func compactsBriefLabel(_ unit: DurationUnit) -> Bool {
        let components = Locale.Language.Components(identifier: locale.identifier)
        let language = components.languageCode?.identifier ?? ""
        let script = components.script?.identifier
        let region = components.region?.identifier
        switch language {
        case "ar", "ast", "br", "chr", "de", "en", "fo", "gaa", "gd", "ia", "ku",
             "mr", "pcm", "sc", "se", "te", "th", "tk", "vec", "vi", "nqo":
            return true
        case "hi": return script == "Latn"
        case "ms": return script != "Arab"
        case "kok": return script == "Latn" || unit != .minute
        case "kn": return unit != .second
        case "ha": return unit <= .hour
        case "so": return unit != .hour
        case "cy": return unit != .hour && unit != .second
        case "sd": return script != "Deva" && unit != .hour && unit != .minute
        case "es":
            switch region {
            case "AR": return unit <= .day || unit == .second
            case "419", "AG", "BB", "BM", "BO", "BQ", "BR", "BS", "BZ", "CA", "CL",
                 "CR", "CU", "CW", "DM", "DO", "EC", "GD", "GT", "GY", "HN", "HT",
                 "KN", "KY", "LC", "MX", "NI", "PA", "PE", "PR", "PY", "SV", "TC",
                 "TT", "US", "UY", "VC", "VE", "VG", "VI": return unit <= .day
            default: return false
            }
        case "uk": return unit <= .week
        case "or": return unit != .week
        case "mn": return unit <= .month
        case "fil": return [.year, .week, .minute, .second].contains(unit)
        case "ca": return unit == .year || unit == .week
        case "ff": return script == "Adlm" && unit != .month && unit != .week
        case "is", "ti": return unit == .year
        case "nn": return unit == .month || unit == .week
        case "hy": return [.month, .hour, .minute].contains(unit)
        case "ceb", "ro": return unit == .week
        case "ksh": return unit >= .day
        case "jv": return unit == .day || unit == .hour
        case "ps": return unit == .day || unit == .minute
        case "fa", "ka", "pl", "pt", "ug": return unit >= .hour
        case "id", "yo": return unit == .minute
        case "fr": return region == "CA"
        default: return false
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
        let width: String
        switch style {
        case .abbreviated, .brief: width = "unit-narrow"
        case .short: width = "unit-short"
        default: width = "unit"
        }
        func combine(_ left: String, _ right: String, key: String) -> String? {
            guard let pattern = AppleICULocaleData.localeString(locale: locale.identifier,
                path: "listPattern/\(width)/\(key)") else { return nil }
            return pattern.replacingOccurrences(of: "{0}", with: left)
                .replacingOccurrences(of: "{1}", with: right)
        }
        guard let first = parts.first else { return "" }
        if parts.count == 1 { return first }
        if parts.count == 2 {
            return combine(first, parts[1], key: beforeClock ? "end" : "2")
        }
        guard var result = combine(first, parts[1], key: "start") else { return nil }
        for index in 2..<parts.count {
            guard let combined = combine(result, parts[index], key: index == parts.count - 1 ? "end" : "middle") else { return nil }
            result = combined
        }
        return result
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
