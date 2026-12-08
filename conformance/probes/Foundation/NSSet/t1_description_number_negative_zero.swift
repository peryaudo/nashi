// SPDX-License-Identifier: Apache-2.0
// T1: description of a set whose one member is NSNumber(value: -0.0): text and code units.
import Foundation
import ProbeKit

/// The UTF-16 code units of a text.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSSet_t1_description_number_negative_zero(_ r: Recorder) {
    let d = NSSet(array: [NSNumber(value: -0.0)]).description
    r.record("text", d)
    r.record("units", units(d))
}
