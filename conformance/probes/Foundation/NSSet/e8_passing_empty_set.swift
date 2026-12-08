// SPDX-License-Identifier: Apache-2.0
// E8: objects(passingTest:) on an empty set: calls of the block.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_e8_passing_empty_set(_ r: Recorder) {
    var calls = 0
    let o = NSSet().objects(passingTest: { _, _ in
        calls += 1
        return true
    })
    r.record("calls", calls)
    r.record("count", o.count)
}
