// SPDX-License-Identifier: Apache-2.0
// Two classes of the area Foundation/DateFormatter, declared here as far as the area
// Foundation/JSONDecoder names them (docs/spec/Foundation/JSONDecoder.md, "What Nashi declares"):
// the payload type of `JSONDecoder.DateDecodingStrategy.formatted(_:)`, its superclass, the four
// properties the public probes of the decoder set, and the one method the strategy reads a
// string with. Declared from https://developer.apple.com/documentation/foundation/formatter,
// https://developer.apple.com/documentation/foundation/dateformatter and the pages of the five
// members. No member states a selector; the area Foundation/DateFormatter decides them and
// declares the rest. A string is parsed by ICU with the pattern, the locale with the calendar's
// identifier, and the time zone of the formatter, strictly, must be read to its end, and takes
// the fields it does not hold from 1 January 2000
// (docs/spec/Foundation/JSONDecoder.md, "What Nashi implements").

import ObjectiveC
import FoundationEssentials
internal import _FoundationICU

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

    /// The earliest date a two-digit year stands for when nothing else is set: 31 December 1949
    /// (https://developer.apple.com/documentation/foundation/dateformatter/twodigitstartdate), at
    /// midnight UTC, in milliseconds since 1970 as ICU counts.
    private static let twoDigitStart: Double = -631_238_400_000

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
        udat_set2DigitYearStart(format, Self.twoDigitStart, &status)
        guard let parsed = ucal_clone(udat_getCalendar(format), &status), status.rawValue <= U_ZERO_ERROR.rawValue else {
            return nil
        }
        defer { ucal_close(parsed) }
        ucal_setMillis(parsed, Self.missingFields(in: zone), &status)
        var position: Int32 = 0
        udat_parseCalendar(format, parsed, text, Int32(text.count), &position, &status)
        let milliseconds = ucal_getMillis(parsed, &status)
        guard status.rawValue <= U_ZERO_ERROR.rawValue, position == Int32(text.count) else {
            return nil
        }
        return Date(timeIntervalSince1970: milliseconds / 1000)
    }

    /// The instant whose fields stand for those the text does not hold, in milliseconds since
    /// 1970: midnight of 1 January 2000 in the formatter's time zone, as the public goldens of
    /// Foundation/DateFormatter record it (`defaultDate_nil_time_only_parse`, `date_from_year_only`).
    private static func missingFields(in zone: TimeZone) -> Double {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = zone
        guard let start = gregorian.date(from: DateComponents(year: 2000, month: 1, day: 1)) else {
            fatalError("DateFormatter.date(from:): the Gregorian calendar has no 1 January 2000 in \(zone.identifier)")
        }
        return start.timeIntervalSince1970 * 1000
    }
}
