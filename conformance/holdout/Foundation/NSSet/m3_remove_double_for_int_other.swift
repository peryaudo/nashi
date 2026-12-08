// SPDX-License-Identifier: Apache-2.0
// M3: remove(NSNumber(value: 2.0)) when NSNumber(value: 2) is a member of three: count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_m3_remove_double_for_int_other(_ r: Recorder) {
    let m = NSMutableSet()
    for i in [1, 2, 3] { m.add(NSNumber(value: i)) }
    m.remove(NSNumber(value: 2.0))
    r.record("count", m.count)
}
