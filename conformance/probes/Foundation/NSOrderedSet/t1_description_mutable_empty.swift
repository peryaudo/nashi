// SPDX-License-Identifier: Apache-2.0
// T1: description of an NSMutableOrderedSet (empty).
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_t1_description_mutable_empty(_ r: Recorder) {
    let s = NSMutableOrderedSet()
    let d = s.description
    r.record("text", d)
    r.record("utf16", d.utf16.map { Int($0) })
}
