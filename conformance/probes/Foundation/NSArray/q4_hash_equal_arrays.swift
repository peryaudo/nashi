// SPDX-License-Identifier: Apache-2.0
// Q4: whether two equal arrays have equal hashes.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_q4_hash_equal_arrays(_ r: Recorder) {
    r.record("equal", strs(["a", "b", "c"]).hash == strs(["a", "b", "c"]).hash)
}
