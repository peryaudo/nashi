// SPDX-License-Identifier: Apache-2.0
// Two classes of the area Foundation/DateFormatter, declared here as far as the area
// Foundation/JSONDecoder names them (docs/spec/Foundation/JSONDecoder.md, "What Nashi declares"):
// the payload type of `JSONDecoder.DateDecodingStrategy.formatted(_:)`, its superclass, the four
// properties the public probes of the decoder set, and the one method the strategy reads a
// string with. Declared from https://developer.apple.com/documentation/foundation/formatter,
// https://developer.apple.com/documentation/foundation/dateformatter and the pages of the five
// members. No member states a selector; the area Foundation/DateFormatter decides them and
// declares the rest. A string is parsed as CoreFoundation's CFDateFormatter.c does it
// (swift-corelibs-foundation, Apple's OSS): by ICU with the pattern, the locale with the
// calendar's identifier, and the time zone of the formatter, strictly, into a cleared calendar
// whose year is 12000 (whose era is 1 under the Chinese calendar and the current one under the
// Japanese); may leave only whitespace unread; and has a two-digit or missing year read
// against 1 January 1950 outside those two calendars (docs/spec/Foundation/JSONDecoder.md, "What Nashi implements").

import ObjectiveC
import FoundationEssentials
internal import _FoundationICU
internal import NashiRuntime

@objc(NSFormatter)
open class Formatter: NSObject {
}

@objc(NSDateFormatter)
open class DateFormatter: Formatter, @unchecked Sendable {
    private let monitor = ThreadingMonitor()
    private var pattern = ""
    private var chosenLocale: Locale?
    private var chosenTimeZone: TimeZone?
    private var chosenCalendar: Calendar?

    /// The earliest date a two-digit year stands for when nothing else is set: 1 January 1950 at
    /// midnight UTC, in milliseconds since 1970 as ICU counts (CoreFoundation's `CFDateFormatter.c`
    /// in swift-corelibs-foundation, Apple's OSS; `date_formatted_two_digit_year_start_instant`).
    private static let twoDigitStart: Double = -631_152_000_000

    // Each value with the default it stands for: the user's locale, the system's time zone, and
    // the calendar of the locale (docs/spec/Foundation/DateFormatter.md).
    private var currentLocale: Locale { chosenLocale ?? Locale.current }
    private var currentTimeZone: TimeZone { chosenTimeZone ?? TimeZone.current }
    private var currentCalendar: Calendar { chosenCalendar ?? currentLocale.calendar }

    open var dateFormat: String! {
        get { monitor.held { pattern } }
        set { monitor.held { pattern = newValue ?? "" } }
    }

    open var calendar: Calendar! {
        get { monitor.held { currentCalendar } }
        set { monitor.held { chosenCalendar = newValue } }
    }

    open var locale: Locale! {
        get { monitor.held { currentLocale } }
        set { monitor.held { chosenLocale = newValue } }
    }

    open var timeZone: TimeZone! {
        get { monitor.held { currentTimeZone } }
        set { monitor.held { chosenTimeZone = newValue } }
    }

    open func date(from string: String) -> Date? {
        let (pattern, locale, zone, calendar) = monitor.held { (pattern, currentLocale, currentTimeZone, currentCalendar) }
        var components = Locale.Components(locale: locale)
        components.calendar = calendar.identifier
        let identifier = Locale(components: components).identifier
        let zoneName = Array(zone.identifier.utf16), patternText = Array(pattern.utf16), text = Array(string.utf16)
        var status = U_ZERO_ERROR
        guard let format = udat_open(UDAT_PATTERN, UDAT_PATTERN, identifier, zoneName, Int32(zoneName.count),
                                     patternText, Int32(patternText.count), &status), status.rawValue <= U_ZERO_ERROR.rawValue else {
            return nil
        }
        defer { udat_close(format) }
        udat_setLenient(format, 0)
        let countsEras = calendar.identifier == .chinese || calendar.identifier == .japanese
        guard let parsed = ucal_clone(udat_getCalendar(format), &status), status.rawValue <= U_ZERO_ERROR.rawValue else {
            return nil
        }
        defer { ucal_close(parsed) }
        Self.prepare(parsed, for: calendar.identifier, &status)
        if !countsEras {
            udat_set2DigitYearStart(format, Self.instant(of: parsed, &status), &status)
        }
        var position: Int32 = 0
        udat_parseCalendar(format, parsed, text, Int32(text.count), &position, &status)
        guard status.rawValue <= U_ZERO_ERROR.rawValue, Self.isWhitespace(text[Int(position)...]) else {
            return nil
        }
        let milliseconds = countsEras ? ucal_getMillis(parsed, &status) : Self.resolvingTwoDigitYear(of: parsed, &status)
        guard status.rawValue <= U_ZERO_ERROR.rawValue else {
            return nil
        }
        return Date(timeIntervalSince1970: milliseconds / 1000)
    }

    /// Clears the calendar the text is parsed into and sets what CoreFoundation's
    /// `CFDateFormatterGetAbsoluteTimeFromString` sets: era 1 under the Chinese calendar, the
    /// current era under the Japanese one, and otherwise the year 12000. ICU counts the Japanese
    /// eras up to the current one, so the last era it knows stands for the era of now.
    private static func prepare(_ parsed: UnsafeMutablePointer<UCalendar?>, for identifier: Calendar.Identifier, _ status: inout UErrorCode) {
        ucal_clear(parsed)
        switch identifier {
        case .chinese: ucal_set(parsed, UCAL_ERA, 1)
        case .japanese: ucal_set(parsed, UCAL_ERA, ucal_getLimit(parsed, UCAL_ERA, UCAL_MAXIMUM, &status))
        default: ucal_set(parsed, UCAL_YEAR, 12000)
        }
    }

    /// The instant the prepared calendar stands for, read from a copy so that the calendar the
    /// text is parsed into keeps only the fields `prepare` set. CoreFoundation lets ICU's
    /// two-digit years count from the start of the year 12000 of the formatter's own calendar and
    /// time zone, so a year in 12000 to 12099 after the parse is a two-digit year or no year.
    private static func instant(of prepared: UnsafeMutablePointer<UCalendar?>, _ status: inout UErrorCode) -> Double {
        guard let copy = ucal_clone(prepared, &status) else {
            return .nan
        }
        defer { ucal_close(copy) }
        return ucal_getMillis(copy, &status)
    }

    /// Whether what the parse left is whitespace only, as `CharacterSet.whitespaces` counts it
    /// (swift-corelibs-foundation's `DateFormatter.date(from:)`; `date_formatted_format_set_empty`).
    private static func isWhitespace(_ rest: ArraySlice<UInt16>) -> Bool {
        String(decoding: rest, as: UTF16.self).unicodeScalars.allSatisfy { CharacterSet.whitespaces.holds($0.value) }
    }

    /// The instant of the parsed calendar once a year of 12000 to 12099 is read against the
    /// two-digit start, as CoreFoundation's `__CFDateFormatterHandleAmbiguousYear` does: the
    /// year's last two digits in the century of the start year, or the next century when they
    /// come before it; on the start year itself, the next century when the date falls before
    /// the start instant.
    private static func resolvingTwoDigitYear(of parsed: UnsafeMutablePointer<UCalendar?>, _ status: inout UErrorCode) -> Double {
        let year = ucal_get(parsed, UCAL_YEAR, &status)
        guard (12000...12099).contains(year) else {
            return ucal_getMillis(parsed, &status)
        }
        guard let start = ucal_clone(parsed, &status) else {
            return .nan
        }
        defer { ucal_close(start) }
        ucal_clear(start)
        ucal_setMillis(start, twoDigitStart, &status)
        let startYear = ucal_get(start, UCAL_YEAR, &status)
        let twoDigits = year - 12000, century = startYear / 100 * 100
        let resolved: Int32
        if startYear % 100 < twoDigits {
            resolved = century + twoDigits
        } else if twoDigits < startYear % 100 {
            resolved = century + 100 + twoDigits
        } else {
            ucal_set(parsed, UCAL_YEAR, startYear)
            resolved = ucal_getMillis(parsed, &status) >= twoDigitStart ? startYear : startYear + 100
        }
        ucal_set(parsed, UCAL_YEAR, resolved)
        return ucal_getMillis(parsed, &status)
    }
}
