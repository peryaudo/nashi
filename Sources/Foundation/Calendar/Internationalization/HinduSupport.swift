// SPDX-License-Identifier: Apache-2.0
// What the Hindu and Vietnamese calendars of ThirdParty/icu take from Nashi: the conversion of a double to an
// integer, and the time zone, the week data of the locale and the weekend, which are those of a
// Gregorian ICU calendar of the same zone and locale. Compiled with them into
// FoundationInternationalization (Sources/ObjCRuntime/build-frameworks).

internal import _FoundationICU

#if canImport(Glibc)
import Glibc
#elseif canImport(Darwin)
import Darwin
#endif

private let millisecondsOfADay = 86400000.0

/// A double stored in an `int32_t`, as the C sources do: truncated toward zero; NaN is 0 and a
/// value out of range saturates, as the conversion instruction of arm64 gives.
@inline(__always)
func _hinduInt32(_ value: Double) -> Int {
    if value.isNaN { return 0 }
    if value >= 2147483647.0 { return Int(Int32.max) }
    if value <= -2147483648.0 { return Int(Int32.min) }
    return Int(value)
}

/// The zone, week data and weekend of the calendar: a Gregorian ICU calendar of the same zone
/// and locale. Each use sets all the state it reads.
final class _CalendarZone {
    let ucalendar: UnsafeMutablePointer<UCalendar?>

    init(_ ucalendar: UnsafeMutablePointer<UCalendar?>) {
        self.ucalendar = ucalendar
    }

    deinit {
        ucal_close(ucalendar)
    }

    /// TimeZone::getOffset(millis, false, raw, dst).
    func offsets(at millis: Double, _ status: inout UErrorCode) -> (raw: Int, dst: Int) {
        ucal_setMillis(ucalendar, millis, &status)
        let raw = ucal_get(ucalendar, UCAL_ZONE_OFFSET, &status)
        let dst = ucal_get(ucalendar, UCAL_DST_OFFSET, &status)
        return (Int(raw), Int(dst))
    }

    /// The instant of a wall time, `millis` (the julian day's midnight in milliseconds) plus
    /// `millisInDay`, as Calendar::computeTime finds it for a lenient calendar whose repeated
    /// and skipped wall times are UCAL_WALLTIME_LAST.
    func instant(julianDay: Int, millisInDay: Double, _ status: inout UErrorCode) -> Double {
        let carried = floor(millisInDay / millisecondsOfADay)
        let day = julianDay + Int(carried)
        let inDay = millisInDay - carried * millisecondsOfADay
        ucal_clear(ucalendar)
        ucal_set(ucalendar, UCAL_JULIAN_DAY, Int32(truncatingIfNeeded: day))
        ucal_set(ucalendar, UCAL_MILLISECONDS_IN_DAY, Int32(inDay))
        return ucal_getMillis(ucalendar, &status)
    }

    func isWeekend(_ date: UDate, _ status: inout UErrorCode) -> Bool {
        ucal_isWeekend(ucalendar, date, &status).boolValue
    }

    func attribute(_ attribute: UCalendarAttribute) -> Int {
        Int(ucal_getAttribute(ucalendar, attribute))
    }

    func setAttribute(_ attribute: UCalendarAttribute, _ value: Int32) {
        ucal_setAttribute(ucalendar, attribute, value)
    }
}
