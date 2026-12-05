// SPDX-License-Identifier: Apache-2.0
// B9: an NSArray handed to a parameter of type [Any]: x.isEqual(to: y as! [Any]).
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_b9_nsarray_as_any_parameter(_ r: Recorder) {
    let x = strs(["a", "b"])
    let y = strs(["a", "b"])
    r.record("equal", x.isEqual(to: y as! [Any]))
}
