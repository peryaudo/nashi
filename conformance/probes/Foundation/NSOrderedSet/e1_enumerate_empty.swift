// SPDX-License-Identifier: Apache-2.0
// E1: enumerateObjects(_:) on the empty set: number of calls.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_e1_enumerate_empty(_ r: Recorder) {
    var calls = 0
    NSOrderedSet().enumerateObjects { _, _, _ in calls += 1 }
    r.record("calls", calls)
}
