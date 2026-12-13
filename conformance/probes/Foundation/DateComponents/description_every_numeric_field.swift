// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_description_every_numeric_field(_ r: Recorder) {
    var c = DateComponents(era: 1, year: 2, month: 3, day: 4, hour: 5, minute: 6, second: 7, nanosecond: 8, weekday: 9, weekdayOrdinal: 10, quarter: 11, weekOfMonth: 12, weekOfYear: 13, yearForWeekOfYear: 14)
    c.dayOfYear = 15
    c.isLeapMonth = false
    c.isRepeatedDay = true
    r.record("description", c.description)
}
