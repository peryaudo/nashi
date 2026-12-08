// SPDX-License-Identifier: Apache-2.0
// X2: whether index(of:) of each member equals its position on 50 numbers.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_x2_index_of_each_member(_ r: Recorder) {
    let m = NSMutableOrderedSet()
    for i in (0..<50).map({ ($0 * 7) % 50 }) { m.add(NSNumber(value: i)) }
    var ok = true
    for i in 0..<m.count where m.index(of: m.object(at: i)) != i { ok = false }
    r.record("equal", ok)
}
