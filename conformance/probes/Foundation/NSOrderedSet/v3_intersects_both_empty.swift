// SPDX-License-Identifier: Apache-2.0
// V3: intersects(_:) of two empty sets.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_v3_intersects_both_empty(_ r: Recorder) {
    let x = NSOrderedSet(), y = NSOrderedSet()
    r.record("intersects", x.intersects(y))
}
