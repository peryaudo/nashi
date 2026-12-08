// SPDX-License-Identifier: Apache-2.0
// L7: count(for: NSNumber(value: 1.0)) when NSNumber(value: 1) was added twice.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_l7_double_after_int(_ r: Recorder) {
    let c = NSCountedSet(capacity: 0)
    c.add(NSNumber(value: 1))
    c.add(NSNumber(value: 1))
    r.record("count_for_double", c.count(for: NSNumber(value: 1.0)))
}
