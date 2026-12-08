// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/dateformatter: the class as the
// payload of `JSONEncoder.DateEncodingStrategy.formatted(_:)`
// (https://developer.apple.com/documentation/foundation/jsonencoder/dateencodingstrategy-swift.enum/formatted(_:)),
// with the members of `DateFormatter` the public probes of `Foundation/JSONEncoder` name and the
// one the strategy calls. Its other members are not declared
// (docs/spec/Foundation/JSONEncoder.md, "On the target"). The one class of the target: the probes
// of `Foundation/Date` use its `timeZone` too (docs/spec/Foundation/Date.md, A27).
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
        // before scaling (goldens of Foundation/JSONEncoder date_formatted_fraction_* and
        // Foundation/DateFormatter/string_from_fraction_*).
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
