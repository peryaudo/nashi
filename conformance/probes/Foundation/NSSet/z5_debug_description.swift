// SPDX-License-Identifier: Apache-2.0
// Z5: NSNull().debugDescription as text and code units.
import Foundation
import ProbeKit

/// The UTF-16 code units of a text.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSSet_z5_debug_description(_ r: Recorder) {
    let t = NSNull().debugDescription
    r.record("text", t)
    r.record("units", units(t))
}
