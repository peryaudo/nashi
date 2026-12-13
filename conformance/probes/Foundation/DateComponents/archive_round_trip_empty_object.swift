// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_archive_round_trip_empty_object(_ r: Recorder) {
    func showN(_ c: NSDateComponents) -> String {
        let f: [Int] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { String($0) }.joined(separator: ",")
    }
    let n = NSDateComponents()
    let data = try! NSKeyedArchiver.archivedData(withRootObject: n, requiringSecureCoding: true)
    let back = try! NSKeyedUnarchiver.unarchivedObject(ofClass: NSDateComponents.self, from: data)!
    r.record("fields", showN(back))
    r.record("leap", back.isLeapMonth)
    r.record("repeated", back.isRepeatedDay)
    r.record("calendar", back.calendar == nil)
}
