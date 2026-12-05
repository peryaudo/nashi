// SPDX-License-Identifier: Apache-2.0
// T9: String(describing:) and interpolation against description, on numbers.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

func probe_Foundation_NSArray_t9_string_describing_other(_ r: Recorder) {
    let a = nums([3, 4])
    r.record("describing", String(describing: a) == a.description)
    r.record("interpolation", "\(a)" == a.description)
}
