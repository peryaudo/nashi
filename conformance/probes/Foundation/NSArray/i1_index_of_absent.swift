// SPDX-License-Identifier: Apache-2.0
// I1: index(of: "z") on a, b, a, b: whether NSNotFound.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_i1_index_of_absent(_ r: Recorder) {
    let a = strs(["a", "b", "a", "b"])
    r.record("not_found", a.index(of: "z") == NSNotFound)
}
