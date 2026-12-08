// SPDX-License-Identifier: Apache-2.0
// Q9: intersects(_:) of NSSet() with [].
import Foundation
import ProbeKit

func probe_Foundation_NSSet_q9_intersects_empty_empty(_ r: Recorder) {
    let s = NSSet()
    let o: Set<AnyHashable> = []
    r.record("intersects", s.intersects(o))
}
