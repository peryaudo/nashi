// SPDX-License-Identifier: Apache-2.0
// The ICU date format behind a DateFormatter, set up as Apple's swiftlang/swift-corelibs-foundation
// sets up a CFDateFormatter (at tag swift-6.4.3-RELEASE, commit 8ddfb630bbb5, the pin of
// toolchain/PINS.json; THIRD_PARTY_NOTICES.md, row CFDateFormatter;
// Sources/CoreFoundation/CFDateFormatter.c: `__ResetUDateFormat`, `__SetCalendarProperties`,
// `__ApplyUDateFormatSymbol`, `CFDateFormatterSetFormat`,
// `CFDateFormatterCreateStringWithAbsoluteTime`, `CFDateFormatterGetAbsoluteTimeFromString`,
// `__CFDateFormatterHandleAmbiguousYear`, `CFDateFormatterCreateDateFormatFromTemplate`, and
// `CFDateFormatterCopyProperty`), with the oracle's answers where the simulator differs
// (docs/spec/Foundation/DateFormatter.md). ICU is the toolchain's (ADR-0041).
//
// A value is made from all the settings at once and made again when one changes.

internal import _FoundationICU

/// The settings a format is made from; nil stands for a setting nobody assigned.
struct ICUDateFormatSettings {
    var localeIdentifier: String
    var dateStyle: UInt
    var timeStyle: UInt
    var timeZoneIdentifier: String
    /// The identifier of the assigned calendar, as ICU names it. The week fields follow the
    /// locale, not the calendar's first weekday and minimum days in the first week
    /// (`calendar_first_weekday_used_for_week_fields`).
    var calendarIdentifier: String?
    var isLenient: Bool?
    var relative = false
    /// The assigned format. Relative formatting leaves it out, whichever of the two was set
    /// first, and the pattern is then the empty one
    /// (`doesRelativeDateFormatting_distant_date_with_dateFormat`,
    /// `doesRelativeDateFormatting_set_before_dateFormat`).
    var format: String?
    var twoDigitStartDate: Date?
    var defaultDate: Date?
    var gregorianStartDate: Date?
    var context: UDisplayContext?
    var symbols: [ICUDateFormatter.Symbols: [String]] = [:]
    var amSymbol: String?
    var pmSymbol: String?
}

final class ICUDateFormatter {
    enum Symbols: CaseIterable {
        case eras, longEras
        case months, shortMonths, veryShortMonths
        case standaloneMonths, shortStandaloneMonths, veryShortStandaloneMonths
        case weekdays, shortWeekdays, veryShortWeekdays
        case standaloneWeekdays, shortStandaloneWeekdays, veryShortStandaloneWeekdays
        case quarters, shortQuarters, standaloneQuarters, shortStandaloneQuarters

        var icu: UDateFormatSymbolType {
            switch self {
            case .eras: UDAT_ERAS
            case .longEras: UDAT_ERA_NAMES
            case .months: UDAT_MONTHS
            case .shortMonths: UDAT_SHORT_MONTHS
            case .veryShortMonths: UDAT_NARROW_MONTHS
            case .standaloneMonths: UDAT_STANDALONE_MONTHS
            case .shortStandaloneMonths: UDAT_STANDALONE_SHORT_MONTHS
            case .veryShortStandaloneMonths: UDAT_STANDALONE_NARROW_MONTHS
            case .weekdays: UDAT_WEEKDAYS
            case .shortWeekdays: UDAT_SHORT_WEEKDAYS
            case .veryShortWeekdays: UDAT_NARROW_WEEKDAYS
            case .standaloneWeekdays: UDAT_STANDALONE_WEEKDAYS
            case .shortStandaloneWeekdays: UDAT_STANDALONE_SHORT_WEEKDAYS
            case .veryShortStandaloneWeekdays: UDAT_STANDALONE_NARROW_WEEKDAYS
            case .quarters: UDAT_QUARTERS
            case .shortQuarters: UDAT_SHORT_QUARTERS
            case .standaloneQuarters: UDAT_STANDALONE_QUARTERS
            case .shortStandaloneQuarters: UDAT_STANDALONE_SHORT_QUARTERS
            }
        }

        /// ICU counts weekdays from 1.
        var firstIndex: Int32 {
            switch self {
            case .weekdays, .shortWeekdays, .veryShortWeekdays, .standaloneWeekdays, .shortStandaloneWeekdays, .veryShortStandaloneWeekdays: 1
            default: 0
            }
        }
    }

    private let format: UnsafeMutablePointer<UDateFormat?>
    let settings: ICUDateFormatSettings
    /// The pattern the format uses.
    private(set) var pattern = ""
    /// The calendar identifier of the format's locale, as ICU names it.
    let calendarIdentifier: String
    /// The locale identifier the format is made with.
    let effectiveLocaleIdentifier: String

    static let millisecondsFrom1970To2001 = 978_307_200_000.0
    /// 1950-01-01T00:00:00Z.
    static let twoDigitStart = Date(timeIntervalSinceReferenceDate: -1_609_459_200)
    /// The year a parse starts from, and the start of its two-digit years, so that a year the
    /// text gives in two digits is told from every year it can name.
    private static let parseYear: Int32 = 12000
    private static let parseTwoDigitStart = 316_516_204_800_000.0

    init(_ settings: ICUDateFormatSettings) {
        self.settings = settings
        var locale = settings.localeIdentifier
        if let calendar = settings.calendarIdentifier {
            locale = ICUDateFormatter.locale(locale, withCalendar: calendar)
        }
        effectiveLocaleIdentifier = locale
        calendarIdentifier = ICUDateFormatter.calendarIdentifier(ofLocale: locale)

        let wantRelative = settings.relative && settings.format == nil && settings.dateStyle != 0
        var dateStyle = ICUDateFormatter.icuStyle(settings.dateStyle)
        let timeStyle = ICUDateFormatter.icuStyle(settings.timeStyle)
        if wantRelative {
            dateStyle = UDateFormatStyle(rawValue: dateStyle.rawValue | UDAT_RELATIVE.rawValue)
        }
        let zone = Array(settings.timeZoneIdentifier.utf16)
        var status = U_ZERO_ERROR
        guard let opened = swift_udat_open(timeStyle, dateStyle, locale, zone, Int32(zone.count), nil, 0, &status),
              status.rawValue <= U_ZERO_ERROR.rawValue else {
            preconditionFailure("ICU could not open a date format for the locale \(locale) and the time zone \(settings.timeZoneIdentifier)")
        }
        format = opened
        if wantRelative {
            status = U_ZERO_ERROR
            swift_udat_setContext(format, UDISPCTX_CAPITALIZATION_FOR_UI_LIST_OR_MENU, &status)
        }
        swift_udat_setLenient(format, settings.isLenient == true ? 1 : 0)
        if settings.dateStyle == 0 && settings.timeStyle == 0 {
            swift_udat_applyPattern(format, 0, nil, 0)
        }
        if calendarIdentifier == "gregorian" {
            status = U_ZERO_ERROR
            swift_udat_set2DigitYearStart(format, ICUDateFormatter.udate(ICUDateFormatter.twoDigitStart), &status)
        }
        setCalendarProperties(locale: locale)
        applySymbols()
        if let format = settings.format {
            pattern = settings.relative ? "" : format
            applyPattern(pattern)
        } else {
            pattern = readPattern()
        }
        if let context = settings.context {
            status = U_ZERO_ERROR
            swift_udat_setContext(format, context, &status)
        }
    }

    deinit {
        swift_udat_close(format)
    }

    /// A raw value that is no style's formats as the medium style, as CFDateFormatter.c's
    /// `__CreateCFDateFormatter` makes it (`Style_unlisted_value_as_dateStyle_text`).
    private static func icuStyle(_ style: UInt) -> UDateFormatStyle {
        switch style {
        case 0: UDAT_NONE
        case 1: UDAT_SHORT
        case 3: UDAT_LONG
        case 4: UDAT_FULL
        default: UDAT_MEDIUM
        }
    }

    static func udate(_ date: Date) -> Double {
        date.timeIntervalSinceReferenceDate * 1000 + millisecondsFrom1970To2001
    }

    static func date(_ udate: Double) -> Date {
        Date(timeIntervalSinceReferenceDate: (udate - millisecondsFrom1970To2001) / 1000)
    }

    /// `identifier` with the calendar keyword set to `calendar`.
    static func locale(_ identifier: String, withCalendar calendar: String) -> String {
        var buffer = [CChar](repeating: 0, count: 512)
        let base = Array(identifier.utf8CString.prefix(buffer.count - 1))
        buffer.replaceSubrange(0..<base.count, with: base)
        var status = U_ZERO_ERROR
        let length = swift_uloc_setKeywordValue("calendar", calendar, &buffer, Int32(buffer.count), &status)
        precondition(status.rawValue <= U_ZERO_ERROR.rawValue && Int(length) < buffer.count, "ICU could not name the calendar \(calendar) in the locale \(identifier)")
        return String(decoding: buffer[..<Int(length)].map { UInt8(bitPattern: $0) }, as: UTF8.self)
    }

    /// The calendar ICU gives a locale, by ICU's name.
    static func calendarIdentifier(ofLocale identifier: String) -> String {
        var status = U_ZERO_ERROR
        guard let calendar = swift_ucal_open(nil, 0, identifier, UCAL_DEFAULT, &status), status.rawValue <= U_ZERO_ERROR.rawValue else {
            preconditionFailure("ICU could not open a calendar for the locale \(identifier)")
        }
        defer { swift_ucal_close(calendar) }
        guard let type = swift_ucal_getType(calendar, &status) else {
            preconditionFailure("ICU gives no calendar type for the locale \(identifier)")
        }
        return String(cString: type)
    }

    /// The calendar names ICU has data for.
    static let knownCalendars: Set<String> = {
        var status = U_ZERO_ERROR
        guard let values = swift_ucal_getKeywordValuesForLocale("calendar", "", 0, &status) else {
            preconditionFailure("ICU lists no calendars")
        }
        defer { swift_uenum_close(values) }
        var names: Set<String> = []
        while true {
            var length: Int32 = 0
            guard let name = swift_uenum_next(values, &length, &status) else { break }
            names.insert(String(cString: name))
        }
        return names
    }()

    private func setCalendarProperties(locale: String) {
        var status = U_ZERO_ERROR
        let zone = Array(settings.timeZoneIdentifier.utf16)
        let calendar: OpaquePointer?
        if settings.calendarIdentifier != nil {
            calendar = OpaquePointer(swift_ucal_open(zone, Int32(zone.count), locale, UCAL_DEFAULT, &status))
        } else {
            calendar = OpaquePointer(swift_ucal_clone(swift_udat_getCalendar(format), &status))
        }
        guard let calendar, status.rawValue <= U_ZERO_ERROR.rawValue else {
            preconditionFailure("ICU could not open a calendar for the locale \(locale)")
        }
        let ucal = UnsafeMutablePointer<UCalendar?>(calendar)
        defer { swift_ucal_close(ucal) }
        if let lenient = settings.isLenient {
            swift_ucal_setAttribute(ucal, UCAL_LENIENT, lenient ? 1 : 0)
        }
        status = U_ZERO_ERROR
        swift_ucal_setTimeZone(ucal, zone, Int32(zone.count), &status)
        if let start = settings.gregorianStartDate {
            status = U_ZERO_ERROR
            swift_ucal_setGregorianChange(ucal, ICUDateFormatter.udate(start), &status)
        }
        swift_udat_setCalendar(format, ucal)
    }

    private func applySymbols() {
        for (kind, names) in settings.symbols {
            for (index, name) in names.enumerated() {
                var characters = Array(name.utf16)
                var status = U_ZERO_ERROR
                swift_udat_setSymbols(format, kind.icu, Int32(index) + kind.firstIndex, &characters, Int32(characters.count), &status)
            }
        }
        for (index, name) in [settings.amSymbol, settings.pmSymbol].enumerated() {
            guard let name else { continue }
            var characters = Array(name.utf16)
            var status = U_ZERO_ERROR
            swift_udat_setSymbols(format, UDAT_AM_PMS, Int32(index), &characters, Int32(characters.count), &status)
        }
    }

    private func applyPattern(_ pattern: String) {
        let characters = Array(pattern.utf16)
        swift_udat_applyPattern(format, 0, characters, Int32(characters.count))
    }

    private func readPattern() -> String {
        ICUDateFormatter.read { buffer, capacity, status in
            swift_udat_toPattern(format, 0, buffer, capacity, &status)
        }
    }

    /// The text an ICU function writes into a buffer it is given, grown until the text fits.
    static func read(_ body: (UnsafeMutablePointer<UChar>, Int32, inout UErrorCode) -> Int32) -> String {
        var capacity: Int32 = 256
        while true {
            var status = U_ZERO_ERROR
            var buffer = [UChar](repeating: 0, count: Int(capacity))
            let used = buffer.withUnsafeMutableBufferPointer { body($0.baseAddress!, capacity, &status) }
            if status == U_BUFFER_OVERFLOW_ERROR || used > capacity {
                capacity = used + 1
                continue
            }
            precondition(status.rawValue <= U_ZERO_ERROR.rawValue, "ICU could not write a text: status \(status.rawValue)")
            return String(decoding: buffer[..<Int(used)], as: UTF16.self)
        }
    }

    /// ICU floors to the millisecond, so adding half a millisecond rounds to the nearest one, a
    /// tie toward +infinity. As `CFDateFormatterCreateStringWithAbsoluteTime` does, the 1970
    /// offset is added in seconds before scaling (`date_formatted_fraction_tie_before_1970` of
    /// `Foundation/JSONEncoder`).
    func string(from date: Date) -> String {
        let instant = (date.timeIntervalSinceReferenceDate + ICUDateFormatter.millisecondsFrom1970To2001 / 1000) * 1000 + 0.5
        return ICUDateFormatter.read { buffer, capacity, status in
            swift_udat_format(format, instant, buffer, capacity, nil, &status)
        }
    }

    func symbols(_ kind: Symbols) -> [String] {
        let count = swift_udat_countSymbols(format, kind.icu)
        guard count > kind.firstIndex else { return [] }
        return (kind.firstIndex..<count).map { index in
            ICUDateFormatter.read { buffer, capacity, status in
                swift_udat_getSymbols(format, kind.icu, index, buffer, capacity, &status)
            }
        }
    }

    /// The AM symbol (index 0) or the PM symbol (index 1).
    func dayPeriodSymbol(_ index: Int32) -> String {
        ICUDateFormatter.read { buffer, capacity, status in
            swift_udat_getSymbols(format, UDAT_AM_PMS, index, buffer, capacity, &status)
        }
    }

    var isLenient: Bool {
        swift_udat_isLenient(format) != 0
    }

    /// The date of the format's calendar from which it is Gregorian, nil for a calendar without
    /// one.
    var gregorianChange: Date? {
        var status = U_ZERO_ERROR
        let change = swift_ucal_getGregorianChange(swift_udat_getCalendar(format), &status)
        return status.rawValue <= U_ZERO_ERROR.rawValue ? ICUDateFormatter.date(change) : nil
    }

    /// The date `text` (UTF-16) stands for and the number of its code units the parse used.
    func parse(_ text: [UChar]) -> (date: Date?, used: Int) {
        var status = U_ZERO_ERROR
        guard let parser = swift_udat_clone(format, &status), status.rawValue <= U_ZERO_ERROR.rawValue else {
            preconditionFailure("ICU could not clone a date format")
        }
        defer { swift_udat_close(parser) }
        guard let calendar = swift_ucal_clone(swift_udat_getCalendar(parser), &status), status.rawValue <= U_ZERO_ERROR.rawValue else {
            preconditionFailure("ICU could not clone a calendar")
        }
        defer { swift_ucal_close(calendar) }
        let yearsOfEras = calendarIdentifier == "chinese" || calendarIdentifier == "japanese"
        if !yearsOfEras {
            swift_ucal_clear(calendar)
            swift_ucal_set(calendar, UCAL_YEAR, ICUDateFormatter.parseYear)
            swift_udat_set2DigitYearStart(parser, ICUDateFormatter.parseTwoDigitStart, &status)
        } else if calendarIdentifier == "chinese" {
            swift_ucal_clear(calendar)
            swift_ucal_set(calendar, UCAL_ERA, 1)
        } else {
            let latestEra = swift_ucal_getLimit(calendar, UCAL_ERA, UCAL_MAXIMUM, &status)
            swift_ucal_clear(calendar)
            swift_ucal_set(calendar, UCAL_ERA, latestEra)
        }
        if let defaultDate = settings.defaultDate {
            swift_ucal_setMillis(calendar, ICUDateFormatter.udate(defaultDate), &status)
        }
        var position: Int32 = 0
        swift_udat_parseCalendar(parser, calendar, text, Int32(text.count), &position, &status)
        var milliseconds = swift_ucal_getMillis(calendar, &status)
        guard status.rawValue <= U_ZERO_ERROR.rawValue else {
            return (nil, Int(position))
        }
        if !yearsOfEras {
            let year = swift_ucal_get(calendar, UCAL_YEAR, &status)
            if (ICUDateFormatter.parseYear..<ICUDateFormatter.parseYear + 100).contains(year) {
                let digits = year - ICUDateFormatter.parseYear
                if let start = settings.twoDigitStartDate {
                    swift_ucal_set(calendar, UCAL_YEAR, twoDigitYear(digits, start: start, calendar: calendar))
                    milliseconds = swift_ucal_getMillis(calendar, &status)
                } else if calendarIdentifier == "gregorian" {
                    swift_ucal_set(calendar, UCAL_YEAR, (digits < 50 ? 2000 : 1900) + digits)
                    milliseconds = swift_ucal_getMillis(calendar, &status)
                }
            }
        }
        guard status.rawValue <= U_ZERO_ERROR.rawValue else {
            return (nil, Int(position))
        }
        return (ICUDateFormatter.date(milliseconds), Int(position))
    }

    /// The year of the hundred that starts with the year of `start` whose last two digits are
    /// `digits`; for the digits of that year itself, that year when the parsed instant in it is
    /// not before the start, else the year a hundred later.
    private func twoDigitYear(_ digits: Int32, start: Date, calendar: UnsafeMutablePointer<UCalendar?>) -> Int32 {
        var status = U_ZERO_ERROR
        guard let probe = swift_ucal_clone(calendar, &status) else { preconditionFailure("ICU could not clone a calendar") }
        swift_ucal_clear(probe)
        let startMilliseconds = ICUDateFormatter.udate(start)
        swift_ucal_setMillis(probe, startMilliseconds, &status)
        let startYear = swift_ucal_get(probe, UCAL_YEAR, &status)
        swift_ucal_close(probe)
        let century = startYear / 100 * 100
        if startYear % 100 < digits { return century + digits }
        if digits < startYear % 100 { return century + 100 + digits }
        swift_ucal_set(calendar, UCAL_YEAR, startYear)
        return swift_ucal_getMillis(calendar, &status) >= startMilliseconds ? startYear : startYear + 100
    }

    /// The pattern the locale's pattern generator gives for a template
    /// (`CFDateFormatterCreateDateFormatFromTemplate`), nil when ICU gives none.
    static func pattern(fromTemplate template: String, localeIdentifier: String) -> String? {
        var status = U_ZERO_ERROR
        guard let generator = swift_udatpg_open(localeIdentifier, &status), status.rawValue <= U_ZERO_ERROR.rawValue else {
            return nil
        }
        defer { swift_udatpg_close(generator) }
        let stripDayPeriod = template.contains("J")
        let units = Array(template.utf16)
        var hourLetters = 0
        if let first = units.firstIndex(where: { $0 == 0x6A || $0 == 0x4A }) {
            hourLetters = 1
            if first + 1 < units.count, units[first + 1] == 0x6A || units[first + 1] == 0x4A {
                hourLetters = 2
            }
        }
        var skeleton = [UChar](repeating: 0, count: 768)
        var length = swift_udatpg_getSkeleton(generator, units, Int32(units.count), &skeleton, Int32(skeleton.count), &status)
        guard status.rawValue <= U_ZERO_ERROR.rawValue, Int(length) + hourLetters < skeleton.count else { return nil }
        for _ in 0..<hourLetters {
            skeleton[Int(length)] = 0x6A
            length += 1
        }
        var best = [UChar](repeating: 0, count: 768)
        let bestLength = swift_udatpg_getBestPattern(generator, skeleton, length, &best, Int32(best.count), &status)
        guard status.rawValue <= U_ZERO_ERROR.rawValue, Int(bestLength) <= best.count else { return nil }
        var result = Array(best[..<Int(bestLength)])
        if stripDayPeriod {
            result = stripDayPeriods(result)
        }
        return String(decoding: result, as: UTF16.self)
    }

    /// The pattern without its day-period letters and the white space before each
    /// (`_CFDateFormatterStripAMPMIndicators`).
    private static func stripDayPeriods(_ pattern: [UChar]) -> [UChar] {
        func isDayPeriod(_ c: UChar) -> Bool { c == 0x61 || c == 0x62 || c == 0x42 || c == 0x43 }
        func isSpace(_ c: UChar) -> Bool { Unicode.Scalar(c).map { $0.properties.isWhitespace && $0 != "\n" && $0 != "\r" } ?? false }
        var out = pattern
        var index = 0
        while index < out.count {
            if isDayPeriod(out[index]) {
                var start = index
                while start > 0 && isSpace(out[start - 1]) { start -= 1 }
                var end = start
                while end < out.count && (isDayPeriod(out[end]) || isSpace(out[end])) { end += 1 }
                out.removeSubrange(start..<end)
                index = start
            } else {
                index += 1
            }
        }
        return out
    }
}
