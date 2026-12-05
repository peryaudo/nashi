// SPDX-License-Identifier: Apache-2.0
// E1: enumerateObjects(_:) on an empty array: the number of calls.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_e1_enumerate_empty(_ r: Recorder) {
    var calls = 0
    NSArray().enumerateObjects({ _, _, _ in calls += 1 })
    r.record("calls", calls)
}
