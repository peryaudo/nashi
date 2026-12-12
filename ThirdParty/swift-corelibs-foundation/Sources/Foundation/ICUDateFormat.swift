// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2002-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The ICU date format behind an ISO8601DateFormatter: the locale en_US_POSIX, a Gregorian calendar
// whose weeks start on Monday and need four days, a strict parse, and the two-digit years of 1950
// to 2049. Adapted from swiftlang/swift-corelibs-foundation, tag swift-6.4.3-RELEASE:
// `__CreateCFDateFormatter`, `__ResetUDateFormat`, `__SetCalendarProperties`,
// `CFDateFormatterCreateStringWithAbsoluteTime`, `CFDateFormatterGetAbsoluteTimeFromString` and
// `__CFDateFormatterHandleAmbiguousYear` of `Sources/CoreFoundation/CFDateFormatter.c`. Changed by
// Nashi: written in Swift, with only what an ISO 8601 formatter reaches of the settings, the
// calendars and the ambiguous years. ICU is the toolchain's, whose C functions are named with the
// prefix `swift_`. What a formatter answers is in docs/spec/Foundation/ISO8601DateFormatter.md.

internal import _FoundationICU
import FoundationEssentials

final class ICUDateFormat {
    private let format: UnsafeMutablePointer<UDateFormat?>

    private static let locale = "en_US_POSIX"
    private static let millisecondsFrom1970To2001 = 978_307_200_000.0
    /// 1950-01-01T00:00:00Z, the start of the two-digit years of a Gregorian formatter.
    private static let twoDigitStart = -631_152_000_000.0
    /// The year a parse starts from, and the start of its two-digit years, so that a year the
    /// text does not give, or gives in two digits, is told from every year it can name.
    private static let parseYear: Int32 = 12000
    private static let parseTwoDigitStart = 316_516_204_800_000.0

    init?(pattern: String, timeZone: TimeZone) {
        let zone = Array(timeZone.identifier.utf16)
        var status = U_ZERO_ERROR
        guard let opened = swift_udat_open(UDAT_NONE, UDAT_NONE, Self.locale, zone, Int32(zone.count), nil, 0, &status),
              status.rawValue <= U_ZERO_ERROR.rawValue else {
            return nil
        }
        format = opened
        swift_udat_setLenient(format, 0)
        let characters = Array(pattern.utf16)
        swift_udat_applyPattern(format, 0, characters, Int32(characters.count))
        status = U_ZERO_ERROR
        swift_udat_set2DigitYearStart(format, Self.twoDigitStart, &status)
        status = U_ZERO_ERROR
        guard let calendar = swift_ucal_open(zone, Int32(zone.count), Self.locale, UCAL_DEFAULT, &status),
              status.rawValue <= U_ZERO_ERROR.rawValue else {
            swift_udat_close(format)
            return nil
        }
        swift_ucal_setAttribute(calendar, UCAL_FIRST_DAY_OF_WEEK, Int32(UCAL_MONDAY.rawValue))
        swift_ucal_setAttribute(calendar, UCAL_MINIMAL_DAYS_IN_FIRST_WEEK, 4)
        swift_udat_setCalendar(format, calendar)
        swift_ucal_close(calendar)
    }

    deinit {
        swift_udat_close(format)
    }

    func string(from date: Date) -> String {
        let instant = date.timeIntervalSinceReferenceDate * 1000 + Self.millisecondsFrom1970To2001 + 0.5
        var capacity: Int32 = 64
        while true {
            var status = U_ZERO_ERROR
            var buffer = [UChar](repeating: 0, count: Int(capacity))
            let used = swift_udat_format(format, instant, &buffer, capacity, nil, &status)
            if status == U_BUFFER_OVERFLOW_ERROR || used > capacity {
                capacity = used + 1
                continue
            }
            precondition(status.rawValue <= U_ZERO_ERROR.rawValue, "ICU could not format the date")
            return String(decoding: buffer[..<Int(used)], as: UTF16.self)
        }
    }

    func date(from text: String) -> Date? {
        let characters = Array(text.utf16)
        var status = U_ZERO_ERROR
        guard let parser = swift_udat_clone(format, &status), status.rawValue <= U_ZERO_ERROR.rawValue else {
            return nil
        }
        defer { swift_udat_close(parser) }
        guard let calendar = swift_ucal_clone(swift_udat_getCalendar(parser), &status), status.rawValue <= U_ZERO_ERROR.rawValue else {
            return nil
        }
        defer { swift_ucal_close(calendar) }
        swift_ucal_clear(calendar)
        swift_ucal_set(calendar, UCAL_YEAR, Self.parseYear)
        swift_udat_set2DigitYearStart(parser, Self.parseTwoDigitStart, &status)
        var position: Int32 = 0
        swift_udat_parseCalendar(parser, calendar, characters, Int32(characters.count), &position, &status)
        var milliseconds = swift_ucal_getMillis(calendar, &status)
        guard status.rawValue <= U_ZERO_ERROR.rawValue else {
            return nil
        }
        let year = swift_ucal_get(calendar, UCAL_YEAR, &status)
        if (Self.parseYear..<Self.parseYear + 100).contains(year) {
            swift_ucal_set(calendar, UCAL_YEAR, twoDigitYear(year - Self.parseYear, calendar: calendar))
            milliseconds = swift_ucal_getMillis(calendar, &status)
        }
        guard status.rawValue <= U_ZERO_ERROR.rawValue else {
            return nil
        }
        return Date(timeIntervalSinceReferenceDate: (milliseconds - Self.millisecondsFrom1970To2001) / 1000)
    }

    /// The year of the hundred that starts with the year of 1950-01-01 in the calendar's zone
    /// whose last two digits are `digits`; for the digits of that year itself, that year when the
    /// parsed instant in it is not before the start, else the year a hundred later.
    private func twoDigitYear(_ digits: Int32, calendar: UnsafeMutablePointer<UCalendar?>) -> Int32 {
        var status = U_ZERO_ERROR
        guard let start = swift_ucal_clone(calendar, &status) else { preconditionFailure("ICU could not clone a calendar") }
        swift_ucal_clear(start)
        swift_ucal_setMillis(start, Self.twoDigitStart, &status)
        let startYear = swift_ucal_get(start, UCAL_YEAR, &status)
        swift_ucal_close(start)
        let century = startYear / 100 * 100
        if startYear % 100 < digits { return century + digits }
        if digits < startYear % 100 { return century + 100 + digits }
        swift_ucal_set(calendar, UCAL_YEAR, startYear)
        return swift_ucal_getMillis(calendar, &status) >= Self.twoDigitStart ? startYear : startYear + 100
    }
}
