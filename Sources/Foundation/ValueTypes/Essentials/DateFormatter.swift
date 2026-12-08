// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/dateformatter: the class as the
// payload of `JSONEncoder.DateEncodingStrategy.formatted(_:)`
// (https://developer.apple.com/documentation/foundation/jsonencoder/dateencodingstrategy-swift.enum/formatted(_:))
// and of `JSONDecoder.DateDecodingStrategy.formatted(_:)`
// (https://developer.apple.com/documentation/foundation/jsondecoder/datedecodingstrategy-swift.enum/formatted(_:)),
// with the members of `DateFormatter` the public probes of the two areas name and the one each
// strategy calls. Its other members are not declared (docs/spec/Foundation/JSONEncoder.md, "On
// the target"; docs/spec/Foundation/JSONDecoder.md, "What Nashi declares"). The one class of the
// target: the probes of `Foundation/Date` use its `timeZone` too (docs/spec/Foundation/Date.md,
// A27).
//
// A string is parsed as Apple's swiftlang/swift-corelibs-foundation does it (at tag
// swift-6.4.3-RELEASE, the pin of toolchain/PINS.json; THIRD_PARTY_NOTICES.md, row
// CFDateFormatter; Sources/CoreFoundation/CFDateFormatter.c and, for what may be left unread,
// Sources/Foundation/DateFormatter.swift): by ICU with the pattern, the locale with the
// calendar's identifier, and the time zone of the formatter, strictly, into a cleared calendar
// whose year is 12000, two-digit years counted from 1 January 12000 UTC (whose era is 1 under
// the Chinese calendar and the current one under the Japanese); may leave only whitespace
// unread; has a Japanese year 0 read as the year before the era's first; and has a two-digit
// or missing year read against 1 January 1950 outside those two calendars
// (docs/spec/Foundation/JSONDecoder.md, "What Nashi implements").
//
// Compiled into FoundationEssentials, where the enumeration is declared
// (Sources/ObjCRuntime/build-frameworks, ESSENTIALS_SOURCES). A format string is UTS #35's
// pattern syntax [DFG], which ICU's date format implements; this file hands it the settings.

import ObjectiveC
internal import _FoundationICU
internal import Synchronization
internal import NashiRuntime

@objc(NSDateFormatter)
open class DateFormatter: Formatter {
    private struct Settings {
        var dateFormat = ""
        var locale: Locale?
        var calendar: Calendar?
        var timeZone: TimeZone?
    }

    // No initializer of its own: it inherits Formatter's init() and the required init(coder:).
    private let settings = Mutex(Settings())

    open var dateFormat: String! {
        get { settings.withLock { $0.dateFormat } }
        set { settings.withLock { $0.dateFormat = newValue ?? "" } }
    }

    // Unset (or set to nil), the locale is the user's [loc] and the calendar the locale's; the time
    // zone is `NSTimeZone.default` as it is at each read (docs/spec/Foundation/Date.md, A27;
    // docs/spec/Foundation/DateFormatter.md, `timeZone_set_nil`).
    open var locale: Locale! {
        get { settings.withLock { $0.locale } ?? Locale.current }
        set { settings.withLock { $0.locale = newValue } }
    }

    open var calendar: Calendar! {
        get { settings.withLock { $0.calendar } ?? locale.calendar }
        set { settings.withLock { $0.calendar = newValue } }
    }

    open var timeZone: TimeZone! {
        get { settings.withLock { $0.timeZone } ?? TimeZone.default }
        set { settings.withLock { $0.timeZone = newValue } }
    }

    open func string(from date: Date) -> String {
        let pattern = dateFormat!, locale = self.locale!, calendar = self.calendar!, timeZone = self.timeZone!
        let localeID = icuLocale(locale.identifier, calendar: calendar.identifier.cldrIdentifier)
        let zone = Array(timeZone.identifier.utf16), letters = Array(pattern.utf16)
        var status = U_ZERO_ERROR
        guard let format = swift_udat_open(UDAT_PATTERN, UDAT_PATTERN, localeID, zone, Int32(zone.count), letters, Int32(letters.count), &status),
              status.rawValue <= U_ZERO_ERROR.rawValue else {
            nashiDateFormatterRefused("udat_open", status)
        }
        defer { swift_udat_close(format) }
        // For a calendar keyword it does not hold, ICU opens its default calendar without an error.
        guard let opened = swift_ucal_getType(swift_udat_getCalendar(format), &status), status.rawValue <= U_ZERO_ERROR.rawValue,
              String(cString: opened) == calendar.identifier.cldrIdentifier else {
            nashiDateFormatterRefused("ucal_getType", status)
        }
        guard let weeks = swift_ucal_clone(swift_udat_getCalendar(format), &status), status.rawValue <= U_ZERO_ERROR.rawValue else {
            nashiDateFormatterRefused("ucal_clone", status)
        }
        defer { swift_ucal_close(weeks) }
        swift_ucal_setAttribute(weeks, UCAL_FIRST_DAY_OF_WEEK, Int32(calendar.firstWeekday))
        swift_ucal_setAttribute(weeks, UCAL_MINIMAL_DAYS_IN_FIRST_WEEK, Int32(calendar.minimumDaysInFirstWeek))
        swift_udat_setCalendar(format, weeks)
        // ICU floors to the millisecond, so adding half a millisecond rounds to the nearest one,
        // a tie toward +infinity. As CFDateFormatterCreateStringWithAbsoluteTime
        // (swift-corelibs-foundation, CFDateFormatter.c) does, the 1970 offset is added in seconds
        // before scaling (docs/spec/Foundation/JSONEncoder.md, "Implementation on the target").
        let instant = (date.timeIntervalSinceReferenceDate + 978_307_200) * 1000 + 0.5
        var buffer = [UChar](repeating: 0, count: 64)
        var length = swift_udat_format(format, instant, &buffer, Int32(buffer.count), nil, &status)
        if status == U_BUFFER_OVERFLOW_ERROR {
            status = U_ZERO_ERROR
            buffer = [UChar](repeating: 0, count: Int(length) + 1)
            length = swift_udat_format(format, instant, &buffer, Int32(buffer.count), nil, &status)
        }
        guard status.rawValue <= U_ZERO_ERROR.rawValue else {
            nashiDateFormatterRefused("udat_format", status)
        }
        return String(decoding: buffer[..<Int(length)], as: UTF16.self)
    }

    /// The earliest date a two-digit year stands for when nothing else is set: 1 January 1950 at
    /// midnight UTC, in milliseconds since 1970 as ICU counts (CoreFoundation's `CFDateFormatter.c`
    /// in swift-corelibs-foundation, Apple's OSS; `date_formatted_two_digit_year_start_instant`).
    private static let twoDigitStart: Double = -631_152_000_000
    /// The start of the two-digit years ICU parses with: 1 January 12000 at midnight UTC, a fixed
    /// instant whose year each calendar and time zone count for themselves (CoreFoundation's
    /// `CFDateFormatterGetAbsoluteTimeFromString`; `date_formatted_two_digit_year_turn_west`).
    private static let parseTwoDigitStart: Double = 316_516_204_800_000

    open func date(from string: String) -> Date? {
        let pattern = dateFormat!, locale = self.locale!, calendar = self.calendar!, timeZone = self.timeZone!
        let localeID = icuLocale(locale.identifier, calendar: calendar.identifier.cldrIdentifier)
        let zone = Array(timeZone.identifier.utf16), letters = Array(pattern.utf16), text = Array(string.utf16)
        var status = U_ZERO_ERROR
        guard let format = swift_udat_open(UDAT_PATTERN, UDAT_PATTERN, localeID, zone, Int32(zone.count), letters, Int32(letters.count), &status),
              status.rawValue <= U_ZERO_ERROR.rawValue else {
            return nil
        }
        defer { swift_udat_close(format) }
        swift_udat_setLenient(format, 0)
        let countsEras = calendar.identifier == .chinese || calendar.identifier == .japanese
        guard let parsed = swift_ucal_clone(swift_udat_getCalendar(format), &status), status.rawValue <= U_ZERO_ERROR.rawValue else {
            return nil
        }
        defer { swift_ucal_close(parsed) }
        Self.prepare(parsed, for: calendar.identifier, &status)
        if !countsEras {
            swift_udat_set2DigitYearStart(format, Self.parseTwoDigitStart, &status)
        }
        var position: Int32 = 0
        swift_udat_parseCalendar(format, parsed, text, Int32(text.count), &position, &status)
        guard status.rawValue <= U_ZERO_ERROR.rawValue, Self.isWhitespace(text[Int(position)...]) else {
            return nil
        }
        let daysPastFirst = Self.movingDayToFirst(parsed, &status)
        let milliseconds: Double
        switch calendar.identifier {
        case .japanese: milliseconds = Self.resolvingEraYear(of: parsed, daysPastFirst, &status)
        case .chinese: milliseconds = Self.instant(of: parsed, daysPastFirst, &status)
        default: milliseconds = Self.resolvingTwoDigitYear(of: parsed, daysPastFirst, &status)
        }
        guard status.rawValue <= U_ZERO_ERROR.rawValue else {
            return nil
        }
        return Date(timeIntervalSince1970: milliseconds / 1000)
    }

    /// The simulator checks a parsed day of the month against the most days a month of the
    /// calendar has, not against its own month's length, and counts a day past the month's end
    /// on into the next (`date_formatted_japanese_era_leap_day` here, `date_from_day_past_month_end`
    /// of `Foundation/DateFormatter`); ICU's strict calendar refuses that day. So a day in that
    /// range is set to the first and the days past it, which a lenient copy counts, are returned.
    private static func movingDayToFirst(_ parsed: UnsafeMutablePointer<UCalendar?>, _ status: inout UErrorCode) -> Int32 {
        guard swift_ucal_isSet(parsed, UCAL_DATE) != 0, let first = swift_ucal_clone(parsed, &status) else {
            return 0
        }
        defer { swift_ucal_close(first) }
        swift_ucal_setAttribute(first, UCAL_LENIENT, 1)
        let instant = swift_ucal_getMillis(first, &status)
        swift_ucal_set(first, UCAL_DATE, 1)
        let daysPastFirst = swift_ucal_getFieldDifference(first, instant, UCAL_DATE, &status)
        guard (0..<swift_ucal_getLimit(parsed, UCAL_DATE, UCAL_MAXIMUM, &status)).contains(daysPastFirst) else {
            return 0
        }
        swift_ucal_set(parsed, UCAL_DATE, 1)
        return daysPastFirst
    }

    /// The instant of the parsed calendar, which the strict calendar checks, `days` days on.
    private static func instant(of parsed: UnsafeMutablePointer<UCalendar?>, _ days: Int32, _ status: inout UErrorCode) -> Double {
        guard let moved = swift_ucal_clone(parsed, &status) else {
            return .nan
        }
        defer { swift_ucal_close(moved) }
        swift_ucal_setMillis(moved, swift_ucal_getMillis(parsed, &status), &status)
        swift_ucal_add(moved, UCAL_DATE, days, &status)
        return swift_ucal_getMillis(moved, &status)
    }

    /// Clears the calendar the text is parsed into and sets what CoreFoundation's
    /// `CFDateFormatterGetAbsoluteTimeFromString` sets: era 1 under the Chinese calendar, the
    /// current era under the Japanese one, and otherwise the year 12000. ICU counts the Japanese
    /// eras up to the current one, so the last era it knows stands for the era of now.
    private static func prepare(_ parsed: UnsafeMutablePointer<UCalendar?>, for identifier: Calendar.Identifier, _ status: inout UErrorCode) {
        swift_ucal_clear(parsed)
        switch identifier {
        case .chinese: swift_ucal_set(parsed, UCAL_ERA, 1)
        case .japanese: swift_ucal_set(parsed, UCAL_ERA, swift_ucal_getLimit(parsed, UCAL_ERA, UCAL_MAXIMUM, &status))
        default: swift_ucal_set(parsed, UCAL_YEAR, 12000)
        }
    }

    /// The instant of a parse under the Japanese calendar, where the simulator reads year 0 of an
    /// era as the year before its first (`date_formatted_japanese_year_zero_y`) and ICU's strict
    /// calendar holds the year to 1 and up: the era and year are resolved leniently to their
    /// Gregorian year, which the strict calendar then checks together with every other field.
    private static func resolvingEraYear(of parsed: UnsafeMutablePointer<UCalendar?>, _ daysPastFirst: Int32, _ status: inout UErrorCode) -> Double {
        guard let lenient = swift_ucal_clone(parsed, &status) else {
            return .nan
        }
        defer { swift_ucal_close(lenient) }
        swift_ucal_setAttribute(lenient, UCAL_LENIENT, 1)
        let year = swift_ucal_get(lenient, UCAL_EXTENDED_YEAR, &status)
        swift_ucal_clearField(parsed, UCAL_ERA)
        swift_ucal_clearField(parsed, UCAL_YEAR)
        swift_ucal_set(parsed, UCAL_EXTENDED_YEAR, year)
        return instant(of: parsed, daysPastFirst, &status)
    }

    /// Whether what the parse left is whitespace only, as `CharacterSet.whitespaces` counts it
    /// (swift-corelibs-foundation's `DateFormatter.date(from:)`; `date_formatted_format_set_empty`).
    private static func isWhitespace(_ rest: ArraySlice<UInt16>) -> Bool {
        let whitespace = BuiltInUnicodeScalarSet(type: .whitespace)
        return String(decoding: rest, as: UTF16.self).unicodeScalars.allSatisfy { whitespace.contains($0) }
    }

    /// The instant of the parsed calendar once a year of 12000 to 12099 is read against the
    /// two-digit start, as CoreFoundation's `__CFDateFormatterHandleAmbiguousYear` does: the
    /// year's last two digits in the century of the start year, or the next century when they
    /// come before it; on the start year itself, the next century when the date falls before
    /// the start instant.
    private static func resolvingTwoDigitYear(of parsed: UnsafeMutablePointer<UCalendar?>, _ daysPastFirst: Int32, _ status: inout UErrorCode) -> Double {
        let year = swift_ucal_get(parsed, UCAL_YEAR, &status)
        guard (12000...12099).contains(year) else {
            return instant(of: parsed, daysPastFirst, &status)
        }
        guard let start = swift_ucal_clone(parsed, &status) else {
            return .nan
        }
        defer { swift_ucal_close(start) }
        swift_ucal_clear(start)
        swift_ucal_setMillis(start, twoDigitStart, &status)
        let startYear = swift_ucal_get(start, UCAL_YEAR, &status)
        let twoDigits = year - 12000, century = startYear / 100 * 100
        let resolved: Int32
        if startYear % 100 < twoDigits {
            resolved = century + twoDigits
        } else if twoDigits < startYear % 100 {
            resolved = century + 100 + twoDigits
        } else {
            swift_ucal_set(parsed, UCAL_YEAR, startYear)
            resolved = instant(of: parsed, daysPastFirst, &status) >= twoDigitStart ? startYear : startYear + 100
        }
        swift_ucal_set(parsed, UCAL_YEAR, resolved)
        return instant(of: parsed, daysPastFirst, &status)
    }
}

extension DateFormatter: @unchecked Sendable {}

/// The locale identifier `identifier` with ICU's keyword `calendar` set to `calendar`.
private func icuLocale(_ identifier: String, calendar: String) -> String {
    var buffer = Array(identifier.utf8CString) + [CChar](repeating: 0, count: calendar.utf8.count + 16)
    var status = U_ZERO_ERROR
    let length = swift_uloc_setKeywordValue("calendar", calendar, &buffer, Int32(buffer.count), &status)
    guard status.rawValue <= U_ZERO_ERROR.rawValue, length < buffer.count else {
        nashiDateFormatterRefused("uloc_setKeywordValue", status)
    }
    return String(cString: buffer)
}

/// When ICU refuses the settings, what Apple's class gives is not known: a trap.
private func nashiDateFormatterRefused(_ call: String, _ status: UErrorCode) -> Never {
    nashiUnimplemented("DateFormatter.string(from:)")
}
