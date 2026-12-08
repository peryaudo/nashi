// SPDX-License-Identifier: Apache-2.0
// C5: init(objects:count:) with a nil pointer and count 0 on the designated form: count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c5_nil_pointer(_ r: Recorder) {
    let p: UnsafePointer<AnyObject>? = nil
    let s = NSSet(objects: p, count: 0)
    r.record("count", s.count)
}
