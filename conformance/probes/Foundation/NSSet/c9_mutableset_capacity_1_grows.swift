// SPDX-License-Identifier: Apache-2.0
// C9: NSMutableSet(capacity: 1) given 5 members: count.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSSet_c9_mutableset_capacity_1_grows(_ r: Recorder) {
    let s = NSMutableSet(capacity: 1)
    for i in 0..<5 { s.add(num(i)) }
    r.record("count", s.count)
}
