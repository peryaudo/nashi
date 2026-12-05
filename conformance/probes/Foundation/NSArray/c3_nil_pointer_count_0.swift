// SPDX-License-Identifier: Apache-2.0
// C3: NSArray(objects: nil, count: 0) on the designated form: the count. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_c3_nil_pointer_count_0(_ r: Recorder) {
    let a = NSArray(objects: nil, count: 0)
    r.record("count", a.count)
}
