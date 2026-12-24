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
func probe_UserNotifications_LocalNotifications_calendar_next_leap_day(_ r: Recorder) {
    let before = Date()
    let trigger = UNCalendarNotificationTrigger(dateMatching: components(month: 2, day: 29), repeats: false)
    let next = trigger.nextTriggerDate()
    let found = next.map(fields)
    let delta = next.map { $0.timeIntervalSince(before) }
    r.record("isNil", next == nil)
    r.record("month", found?.month)
    r.record("day", found?.day)
    let call = fields(before)
    r.record("hourIsCallHour", found.map { $0.hour == call.hour })
    r.record("minuteIsCallMinute", found.map { $0.minute == call.minute })
    r.record("secondIsCallSecond", found.map { $0.second == call.second })
    r.record("leapYear", found?.year.map { $0 % 4 == 0 })
    r.record("isFuture", delta.map { $0 > 0 })
}
