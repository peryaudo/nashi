// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_Component_hash_set_all_distinct(_ r: Recorder) {
    let values: [Calendar.Component] = [.era, .year, .month, .day, .hour, .minute, .second, .weekday, .weekdayOrdinal, .quarter, .weekOfMonth, .weekOfYear, .yearForWeekOfYear, .nanosecond, .calendar, .timeZone, .isLeapMonth, .dayOfYear, .isRepeatedDay]
    r.record("count", Set(values).count)
}
