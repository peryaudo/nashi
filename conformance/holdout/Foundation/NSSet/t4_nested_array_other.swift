// SPDX-License-Identifier: Apache-2.0
// T4: description of a set whose one member is an array of three strings: code units.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// The UTF-16 code units of a text.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSSet_t4_nested_array_other(_ r: Recorder) {
    let d = NSSet(array: [NSArray(array: [str("x"), str("y"), str("z")])]).description
    r.record("units", units(d))
}
