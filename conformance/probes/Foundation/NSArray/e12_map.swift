// SPDX-License-Identifier: Apache-2.0
// E12: a.map through the Sequence conformance on a, b, c.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_e12_map(_ r: Recorder) {
    let a = strs(["a", "b", "c"])
    r.record("mapped", a.map { $0 as! String })
}
