// SPDX-License-Identifier: Apache-2.0
// Q3: firstObject and lastObject of the empty set.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_q3_first_last_empty(_ r: Recorder) {
    let s = NSOrderedSet()
    r.record("first_nil", s.firstObject == nil)
    r.record("last_nil", s.lastObject == nil)
}
