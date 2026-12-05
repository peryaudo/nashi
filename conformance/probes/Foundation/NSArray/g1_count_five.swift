// SPDX-License-Identifier: Apache-2.0
// G1: count of the strings a to e.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_g1_count_five(_ r: Recorder) {
    r.record("count", strs(["a", "b", "c", "d", "e"]).count)
}
