// SPDX-License-Identifier: Apache-2.0
// T1: description of a set whose one member is the string hello world: text and code units.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// The UTF-16 code units of a text.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSSet_t1_description_space_other(_ r: Recorder) {
    let d = NSSet(array: [str("hello world")]).description
    r.record("text", d)
    r.record("units", units(d))
}
