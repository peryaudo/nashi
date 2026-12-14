// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func roundTrip(_ formatter: DateFormatter) throws -> DateFormatter? {
    let data = try NSKeyedArchiver.archivedData(withRootObject: formatter, requiringSecureCoding: false)
    let decoder = try NSKeyedUnarchiver(forReadingFrom: data)
    decoder.requiresSecureCoding = false
    return try decoder.decodeTopLevelObject(forKey: NSKeyedArchiveRootObjectKey) as? DateFormatter
}

private func recordSettings(_ formatter: DateFormatter, label: String, into r: Recorder) {
    r.record(label + ".behavior", Int(formatter.formatterBehavior.rawValue))
    r.record(label + ".context", Int(formatter.formattingContext.rawValue))
    r.record(label + ".dateStyle", Int(formatter.dateStyle.rawValue))
    r.record(label + ".timeStyle", Int(formatter.timeStyle.rawValue))
    r.record(label + ".pattern", formatter.dateFormat)
    r.record(label + ".lenient", formatter.isLenient)
    r.record(label + ".relative", formatter.doesRelativeDateFormatting)
    r.record(label + ".generatesCalendarDates", formatter.generatesCalendarDates)
    r.record(label + ".defaultDate", formatter.defaultDate?.timeIntervalSinceReferenceDate)
    r.record(label + ".gregorianStart", formatter.gregorianStartDate?.timeIntervalSinceReferenceDate)
}

func probe_Foundation_DateFormatter_coding_round_trip_settings(_ r: Recorder) {
    do {
        let fresh = DateFormatter()
        if let decoded = try roundTrip(fresh) {
            r.record("fresh.decoded", true)
            recordSettings(decoded, label: "fresh", into: r)
            r.record("fresh.localeMatches", decoded.locale == fresh.locale)
            r.record("fresh.calendarMatches", decoded.calendar == fresh.calendar)
            r.record("fresh.zoneMatches", decoded.timeZone == fresh.timeZone)
            r.record("fresh.twoDigitStartMatches", decoded.twoDigitStartDate == fresh.twoDigitStartDate)
            r.record("fresh.monthsMatch", decoded.monthSymbols == fresh.monthSymbols)
            r.record("fresh.pmMatches", decoded.pmSymbol == fresh.pmSymbol)
        } else {
            r.record("fresh.decoded", false)
        }
    } catch {
        r.record("fresh.threw", true)
    }

    let formatter = DateFormatter()
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(secondsFromGMT: 3_600)!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    calendar.firstWeekday = 3
    calendar.minimumDaysInFirstWeek = 5
    formatter.locale = locale
    formatter.calendar = calendar
    formatter.timeZone = zone
    formatter.formatterBehavior = .behavior10_4
    formatter.formattingContext = .standalone
    formatter.dateStyle = .medium
    formatter.timeStyle = .short
    formatter.dateFormat = "MMMM d, h a"
    formatter.isLenient = true
    formatter.defaultDate = Date(timeIntervalSinceReferenceDate: 12_345)
    formatter.twoDigitStartDate = Date(timeIntervalSinceReferenceDate: -630_720_000)
    formatter.gregorianStartDate = Date(timeIntervalSinceReferenceDate: -12_000_000_000)
    formatter.doesRelativeDateFormatting = true
    formatter.generatesCalendarDates = true
    formatter.monthSymbols = (1...12).map { "Month " + String($0) }
    formatter.amSymbol = "before noon"
    formatter.pmSymbol = "after noon"

    do {
        guard let decoded = try roundTrip(formatter) else {
            r.record("explicit.decoded", false)
            return
        }
        r.record("explicit.decoded", true)
        recordSettings(decoded, label: "explicit", into: r)
        r.record("explicit.locale", decoded.locale?.identifier)
        r.record("explicit.calendar", decoded.calendar.map { String(describing: $0.identifier) })
        r.record("explicit.firstWeekday", decoded.calendar?.firstWeekday)
        r.record("explicit.minimumDaysInFirstWeek", decoded.calendar?.minimumDaysInFirstWeek)
        r.record("explicit.zone", decoded.timeZone?.identifier)
        r.record("explicit.twoDigitStart", decoded.twoDigitStartDate?.timeIntervalSinceReferenceDate)
        r.record("explicit.months", decoded.monthSymbols)
        r.record("explicit.am", decoded.amSymbol)
        r.record("explicit.pm", decoded.pmSymbol)

        // Disable relative phrases before formatting so the recorded text does not depend on today.
        decoded.doesRelativeDateFormatting = false
        decoded.locale = Locale(identifier: "fr_FR")
        r.record("explicit.afterLocaleChange", decoded.string(from: Date(timeIntervalSinceReferenceDate: 43_200)))
    } catch {
        r.record("explicit.threw", true)
    }
}
