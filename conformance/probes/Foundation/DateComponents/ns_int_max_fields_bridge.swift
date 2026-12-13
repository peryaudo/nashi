// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_int_max_fields_bridge(_ r: Recorder) {
    func showN(_ c: NSDateComponents) -> String {
        let f: [Int] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { String($0) }.joined(separator: ",")
    }
    func show(_ c: DateComponents) -> String {
        let f: [Int?] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { $0.map { String($0) } ?? "nil" }.joined(separator: ",")
    }
    let n = NSDateComponents()
    n.year = Int.max
    n.month = Int.max - 1
    n.day = Int.min
    r.record("ns", showN(n))
    let c = n as DateComponents
    r.record("bridged", show(c))
}
