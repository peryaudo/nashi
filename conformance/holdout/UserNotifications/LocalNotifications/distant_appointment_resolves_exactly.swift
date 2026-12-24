// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

private func gregorian(_ zone: String = "UTC") -> Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US_POSIX")
    calendar.timeZone = TimeZone(identifier: zone)!
    return calendar
}

private func components(year: Int? = nil, month: Int? = nil, day: Int? = nil, hour: Int? = nil,
                        minute: Int? = nil, second: Int? = nil, nanosecond: Int? = nil, weekday: Int? = nil) -> DateComponents {
    var value = DateComponents()
    value.calendar = gregorian()
    value.timeZone = TimeZone(identifier: "UTC")
    value.year = year
    value.month = month
    value.day = day
    value.hour = hour
    value.minute = minute
    value.second = second
    value.nanosecond = nanosecond
    value.weekday = weekday
    return value
}

private func fields(_ date: Date) -> DateComponents {
    gregorian().dateComponents([.year, .month, .day, .hour, .minute, .second, .nanosecond, .weekday], from: date)
}

@MainActor
func probe_UserNotifications_LocalNotifications_distant_appointment_resolves_exactly(_ r: Recorder) {
    let parts = components(year: 2088, month: 12, day: 31, hour: 23, minute: 59, second: 59)
    let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: true)
    r.record("sameBack", trigger.dateComponents == parts)
    let found = trigger.nextTriggerDate().map(fields)
    r.record("date", [found?.year, found?.month, found?.day])
    r.record("time", [found?.hour, found?.minute, found?.second])
    let old = UNCalendarNotificationTrigger(dateMatching: components(year: 1999, month: 1, day: 1), repeats: true)
    r.record("oldIsNil", old.nextTriggerDate() == nil)
}
