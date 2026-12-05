// SPDX-License-Identifier: Apache-2.0
// E12: Array(a).count through the Sequence conformance.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_e12_array_init_count(_ r: Recorder) {
    r.record("count", Array(strs(["a", "b", "c"])).count)
}
