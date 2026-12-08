// SPDX-License-Identifier: Apache-2.0
// Z5: description of an NSArray whose one element is NSNull(), as code units.
import Foundation
import ProbeKit

/// The UTF-16 code units of a text.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSSet_z5_in_array(_ r: Recorder) {
    let t = NSArray(array: [NSNull()]).description
    r.record("units", units(t))
}
