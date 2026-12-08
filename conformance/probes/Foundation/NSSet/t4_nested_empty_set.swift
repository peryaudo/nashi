// SPDX-License-Identifier: Apache-2.0
// T4: description of a set whose one member is NSSet(): code units.
import Foundation
import ProbeKit

/// The UTF-16 code units of a text.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSSet_t4_nested_empty_set(_ r: Recorder) {
    let d = NSSet(array: [NSSet()]).description
    r.record("units", units(d))
}
