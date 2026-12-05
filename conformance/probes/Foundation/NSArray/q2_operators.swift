// SPDX-License-Identifier: Apache-2.0
// Q2: == and != between NSArray values with equal and with different contents.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_q2_operators(_ r: Recorder) {
    let a = strs(["a", "b"])
    let b = strs(["a", "b"])
    let c = strs(["a", "c"])
    r.record("eq_equal", a == b)
    r.record("eq_different", a == c)
    r.record("ne_equal", a != b)
    r.record("ne_different", a != c)
}
