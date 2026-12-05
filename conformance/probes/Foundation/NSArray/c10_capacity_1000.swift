// SPDX-License-Identifier: Apache-2.0
// C10: NSMutableArray(capacity: 1000): the count.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_c10_capacity_1000(_ r: Recorder) {
    let m = NSMutableArray(capacity: 1000)
    r.record("count", m.count)
}
