// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_archive_decode_leap_month_absent_and_false(_ r: Recorder) {
    func trip(_ n: NSDateComponents) -> DateComponents {
        let data = try! NSKeyedArchiver.archivedData(withRootObject: n, requiringSecureCoding: true)
        let back = try! NSKeyedUnarchiver.unarchivedObject(ofClass: NSDateComponents.self, from: data)!
        return back as DateComponents
    }
    let absent = NSDateComponents(); absent.year = 2024
    let off = NSDateComponents(); off.year = 2024; off.isLeapMonth = false; off.isRepeatedDay = false
    let on = NSDateComponents(); on.year = 2024; on.isLeapMonth = true; on.isRepeatedDay = true
    let a = trip(absent), f = trip(off), t = trip(on)
    r.record("absentLeap", a.isLeapMonth)
    r.record("absentRepeated", a.isRepeatedDay)
    r.record("falseLeap", f.isLeapMonth)
    r.record("falseRepeated", f.isRepeatedDay)
    r.record("trueLeap", t.isLeapMonth)
    r.record("trueRepeated", t.isRepeatedDay)
    r.record("absentEqualsOriginal", a == (absent as DateComponents))
    r.record("falseEqualsOriginal", f == (off as DateComponents))
    r.record("absentEqualsFalse", a == f)
}
