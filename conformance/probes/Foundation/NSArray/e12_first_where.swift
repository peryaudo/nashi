// SPDX-License-Identifier: Apache-2.0
// E12: a.first(where:) through the Sequence conformance, and a.count beside it.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_e12_first_where(_ r: Recorder) {
    let a = strs(["a", "b", "c"])
    r.record("first", a.first(where: { _ in true }) as? String)
    let n: Int = a.count
    r.record("count", n)
}
