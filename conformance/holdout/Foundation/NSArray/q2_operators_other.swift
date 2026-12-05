// SPDX-License-Identifier: Apache-2.0
// Q2: == and != between NSArray values of numbers with equal and with different contents.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

func probe_Foundation_NSArray_q2_operators_other(_ r: Recorder) {
    let a = nums([4, 5, 6])
    let b = nums([4, 5, 6])
    let c = nums([4, 5])
    r.record("eq_equal", a == b)
    r.record("eq_different", a == c)
    r.record("ne_equal", a != b)
    r.record("ne_different", a != c)
}
