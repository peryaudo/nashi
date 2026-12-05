// SPDX-License-Identifier: Apache-2.0
// C11: NSMutableArray(capacity: -1): the count. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_c11_capacity_negative(_ r: Recorder) {
    let m = NSMutableArray(capacity: -1)
    r.record("count", m.count)
}
