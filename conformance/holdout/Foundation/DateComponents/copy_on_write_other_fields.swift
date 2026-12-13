// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_copy_on_write_other_fields(_ r: Recorder) {
    let a = DateComponents(second: 12, weekday: 4)
    var b = a
    b.second = nil
    b.quarter = 2
    r.record("original", [a.second.map { String($0) } ?? "nil", a.quarter.map { String($0) } ?? "nil"])
    let n = a as NSDateComponents
    n.weekday = 7
    r.record("valueWeekday", a.weekday)
    r.record("objectWeekday", n.weekday)
}
