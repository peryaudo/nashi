// SPDX-License-Identifier: Apache-2.0
// T9: the text of debugDescription for two strings, as text and as UTF-16 code units.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_t9_debug_description_text(_ r: Recorder) {
    let a = NSArray(array: ["a", "b"])
    let s: String = a.debugDescription
    r.record("text", s)
    r.record("units", s.utf16.map { Int($0) })
}
