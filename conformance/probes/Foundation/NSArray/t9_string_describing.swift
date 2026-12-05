// SPDX-License-Identifier: Apache-2.0
// T9: String(describing:) and interpolation against description.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_t9_string_describing(_ r: Recorder) {
    let a = strs(["a", "b"])
    r.record("describing", String(describing: a) == a.description)
    r.record("interpolation", "\(a)" == a.description)
}
