// SPDX-License-Identifier: Apache-2.0
// Q3: [["x"], [], ["y", "z"]] against the same built separately.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_q3_nested_equal_other(_ r: Recorder) {
    let a = NSArray(array: [strs(["x"]), NSArray(), strs(["y", "z"])])
    let b = NSArray(array: [strs(["x"]), NSArray(), strs(["y", "z"])])
    r.record("equal", a.isEqual(to: b as! [Any]))
}
