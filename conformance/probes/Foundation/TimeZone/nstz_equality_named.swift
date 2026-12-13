// SPDX-License-Identifier: Apache-2.0
// U25.
import Foundation
import ProbeKit

private func classPair(_ r: Recorder, _ label: String, _ a: NSTimeZone, _ b: NSTimeZone) {
    r.record("\(label).isEqualTo", a.isEqual(to: b as TimeZone))
    r.record("\(label).isEqual", a.isEqual(b))
    r.record("\(label).operator", a == b)
    r.record("\(label).hash", a.hash == b.hash)
}

func probe_Foundation_TimeZone_nstz_equality_named(_ r: Recorder) {
    let a = NSTimeZone(name: "Asia/Tokyo")!
    classPair(r, "itself", a, a)
    classPair(r, "second", a, NSTimeZone(name: "Asia/Tokyo")!)
    classPair(r, "japan", a, NSTimeZone(name: "Japan")!)
    classPair(r, "seoul", a, NSTimeZone(name: "Asia/Seoul")!)
}
