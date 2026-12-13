// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_unit_raw_values(_ r: Recorder) {
    let all: [(String, NSCalendar.Unit)] = [("era", .era), ("year", .year), ("month", .month), ("day", .day), ("hour", .hour), ("minute", .minute), ("second", .second), ("weekday", .weekday), ("weekdayOrdinal", .weekdayOrdinal), ("quarter", .quarter), ("weekOfMonth", .weekOfMonth), ("weekOfYear", .weekOfYear), ("yearForWeekOfYear", .yearForWeekOfYear), ("nanosecond", .nanosecond), ("dayOfYear", .dayOfYear), ("isRepeatedDay", .isRepeatedDay), ("isLeapMonth", .isLeapMonth), ("calendar", .calendar), ("timeZone", .timeZone)]
    for (name, u) in all { r.record(name, u.rawValue) }
}
