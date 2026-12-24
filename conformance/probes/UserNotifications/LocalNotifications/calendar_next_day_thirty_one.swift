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
func probe_UserNotifications_LocalNotifications_calendar_next_day_thirty_one(_ r: Recorder) {
    let before = Date()
    let trigger = UNCalendarNotificationTrigger(dateMatching: components(day: 31, hour: 12), repeats: true)
    let next = trigger.nextTriggerDate()
    let found = next.map(fields)
    let delta = next.map { $0.timeIntervalSince(before) }
    r.record("isNil", next == nil)
    r.record("day", found?.day)
    r.record("hour", found?.hour)
    r.record("longMonth", found?.month.map { [1, 3, 5, 7, 8, 10, 12].contains($0) })
    r.record("withinTwoMonths", delta.map { $0 > 0 && $0 <= 5_356_800 })
}
