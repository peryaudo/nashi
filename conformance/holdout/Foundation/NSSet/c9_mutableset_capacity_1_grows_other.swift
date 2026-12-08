// SPDX-License-Identifier: Apache-2.0
// C9: NSMutableSet(capacity: 1) given 12 members: count.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSSet_c9_mutableset_capacity_1_grows_other(_ r: Recorder) {
    let s = NSMutableSet(capacity: 1)
    for i in 0..<12 { s.add(num(i * 3)) }
    r.record("count", s.count)
}
