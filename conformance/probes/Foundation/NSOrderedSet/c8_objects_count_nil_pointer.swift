// SPDX-License-Identifier: Apache-2.0
// C8: init(objects:count:) with a nil pointer and count 0.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_c8_objects_count_nil_pointer(_ r: Recorder) {
    let p: UnsafePointer<AnyObject>? = nil
    let s = NSOrderedSet(objects: p, count: 0)
    r.record("count", s.count)
}
