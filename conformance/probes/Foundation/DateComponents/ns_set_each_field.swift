// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_set_each_field(_ r: Recorder) {
    func showN(_ c: NSDateComponents) -> String {
        let f: [Int] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { String($0) }.joined(separator: ",")
    }
    let n = NSDateComponents()
    n.era = 1; n.year = 2; n.month = 3; n.day = 4; n.hour = 5; n.minute = 6; n.second = 7
    n.nanosecond = 8; n.weekday = 9; n.weekdayOrdinal = 10; n.quarter = 11; n.weekOfMonth = 12
    n.weekOfYear = 13; n.yearForWeekOfYear = 14; n.dayOfYear = 15
    r.record("fields", showN(n))
}
