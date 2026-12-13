// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_bridge_other_fields(_ r: Recorder) {
    func show(_ c: DateComponents) -> String {
        let f: [Int?] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { $0.map { String($0) } ?? "nil" }.joined(separator: ",")
    }
    func showN(_ c: NSDateComponents) -> String {
        let f: [Int] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { String($0) }.joined(separator: ",")
    }
    let n = NSDateComponents()
    n.second = 9; n.weekOfYear = 4; n.quarter = 2
    r.record("fields", show(n as DateComponents))
    let v = DateComponents(minute: 3, weekdayOrdinal: 2)
    r.record("back", showN(v as NSDateComponents))
}
