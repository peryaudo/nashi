// SPDX-License-Identifier: Apache-2.0
// Q9: a Swift Set<NSArray> given two equal arrays made separately: its count.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_q9_set_of_arrays(_ r: Recorder) {
    let s: Set<NSArray> = [strs(["a", "b"]), strs(["a", "b"])]
    r.record("count", s.count)
}
