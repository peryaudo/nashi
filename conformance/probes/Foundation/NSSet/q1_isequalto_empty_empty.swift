// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to:) of NSSet() with the Swift set [].
import Foundation
import ProbeKit

func probe_Foundation_NSSet_q1_isequalto_empty_empty(_ r: Recorder) {
    let s = NSSet()
    let o: Set<AnyHashable> = []
    r.record("equal", s.isEqual(to: o))
}
