// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_archive_round_trip_other_fields(_ r: Recorder) {
    let n = NSDateComponents()
    n.second = 41; n.weekOfMonth = 3; n.yearForWeekOfYear = 2001; n.dayOfYear = 200
    n.isRepeatedDay = true
    let data = try! NSKeyedArchiver.archivedData(withRootObject: n, requiringSecureCoding: true)
    let back = try! NSKeyedUnarchiver.unarchivedObject(ofClass: NSDateComponents.self, from: data)!
    r.record("fields", [back.second, back.weekOfMonth, back.yearForWeekOfYear, back.dayOfYear])
    r.record("repeatedDay", back.isRepeatedDay)
    r.record("yearUnset", back.year == NSDateComponentUndefined)
    r.record("equal", back.isEqual(n))
}
