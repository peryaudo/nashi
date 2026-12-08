// SPDX-License-Identifier: Apache-2.0
// Q9: intersects(_:) of NSSet() with ["a"].
import Foundation
import ProbeKit

func probe_Foundation_NSSet_q9_intersects_empty_a(_ r: Recorder) {
    let s = NSSet()
    let o: Set<AnyHashable> = ["a"]
    r.record("intersects", s.intersects(o))
}
