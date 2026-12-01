// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m9_mutableCopy_of_mutable(_ r: Recorder) {
    let m = NSMutableString(string: "abc")
    let mm = m.mutableCopy() as! NSMutableString
    r.record("distinct", mm !== m)
    r.record("equal", mm.isEqual(to: m as String))
    withExtendedLifetime([m, mm]) {}
}
