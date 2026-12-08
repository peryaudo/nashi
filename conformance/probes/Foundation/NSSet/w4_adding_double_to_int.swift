// SPDX-License-Identifier: Apache-2.0
// W4: adding(NSNumber(value: 1.0)) to a set of NSNumber(value: 1): count and, when 1, how the element casts.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_w4_adding_double_to_int(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: 1)])
    let x = s.adding(NSNumber(value: 1.0))
    r.record("count", x.count)
    let e = x.first?.base
    r.record("as_int", x.count == 1 ? (e as? Int) : nil)
    r.record("as_double", x.count == 1 ? (e as? Double) : nil)
}
