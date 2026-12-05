// SPDX-License-Identifier: Apache-2.0
// X3: two equal arrays in an NSSet made from both: the count.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_x3_in_set(_ r: Recorder) {
    let s = NSSet(array: [strs(["a", "b"]), strs(["a", "b"])])
    r.record("count", s.count)
}
