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
func probe_UserNotifications_LocalNotifications_calendar_zone_without_calendar(_ r: Recorder) {
    var parts = DateComponents()
    parts.timeZone = TimeZone(identifier: "Asia/Kolkata")
    parts.hour = 10
    parts.minute = 0
    let next = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false).nextTriggerDate()
    r.record("isNil", next == nil)
    let found = next.map { gregorian("Asia/Kolkata").dateComponents([.hour, .minute], from: $0) }
    r.record("hour", found?.hour)
    r.record("minute", found?.minute)
}
