// SPDX-License-Identifier: Apache-2.0
// T9: the text of String(reflecting: a) for two strings, as text and as UTF-16 code units.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_t9_reflecting_text(_ r: Recorder) {
    let a = NSArray(array: ["a", "b"])
    let s: String = String(reflecting: a)
    r.record("text", s)
    r.record("units", s.utf16.map { Int($0) })
}
