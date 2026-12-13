// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_set_value_for_component_union_of_units(_ r: Recorder) {
    func showN(_ c: NSDateComponents) -> String {
        let f: [Int] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { String($0) }.joined(separator: ",")
    }
    let n = NSDateComponents()
    n.setValue(5, forComponent: [.year, .month])
    r.record("fields", showN(n))
}
