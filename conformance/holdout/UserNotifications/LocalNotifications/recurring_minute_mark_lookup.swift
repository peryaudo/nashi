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
func probe_UserNotifications_LocalNotifications_recurring_minute_mark_lookup(_ r: Recorder) {
    let before = Date()
    let next = UNCalendarNotificationTrigger(dateMatching: components(minute: 45), repeats: true).nextTriggerDate()
    r.record("minute", next.map { fields($0).minute! })
    r.record("second", next.map { fields($0).second! })
    r.record("withinHour", next.map { $0 > before && $0.timeIntervalSince(before) <= 3_600 })
    let unmatched = UNCalendarNotificationTrigger(dateMatching: components(month: 4, day: 31), repeats: false).nextTriggerDate()
    r.record("thirtyFirstAprilIsNil", unmatched == nil)
}
