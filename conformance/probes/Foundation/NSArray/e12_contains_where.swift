// SPDX-License-Identifier: Apache-2.0
// E12: a.contains(where:) through the Sequence conformance.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_e12_contains_where(_ r: Recorder) {
    let a = strs(["a", "b", "c"])
    r.record("b", a.contains(where: { ($0 as? String) == "b" }))
    r.record("z", a.contains(where: { ($0 as? String) == "z" }))
}
