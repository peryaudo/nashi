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

func probe_Foundation_TimeZone_nstz_equality_zero_zones(_ r: Recorder) {
    let a = NSTimeZone(forSecondsFromGMT: 0)
    classPair(r, "gmt", a, NSTimeZone(name: "GMT")!)
    classPair(r, "utc", a, NSTimeZone(name: "UTC")!)
}
