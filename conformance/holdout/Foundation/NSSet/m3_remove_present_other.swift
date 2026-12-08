// SPDX-License-Identifier: Apache-2.0
// M3: remove(_:) of a present number: count and contains.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSSet_m3_remove_present_other(_ r: Recorder) {
    let m = NSMutableSet()
    for i in [4, 5, 6] { m.add(num(i)) }
    m.remove(num(5))
    r.record("count", m.count)
    r.record("contains", m.contains(num(5)))
}
