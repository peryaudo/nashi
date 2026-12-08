// SPDX-License-Identifier: Apache-2.0
// M3: remove(NSNumber(value: 1.0)) when NSNumber(value: 1) is the member: count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_m3_remove_double_for_int(_ r: Recorder) {
    let m = NSMutableSet()
    m.add(NSNumber(value: 1))
    m.remove(NSNumber(value: 1.0))
    r.record("count", m.count)
}
