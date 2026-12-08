// SPDX-License-Identifier: Apache-2.0
// Z5: description of an NSArray of a string and NSNull(), as code units.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// The UTF-16 code units of a text.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSSet_z5_in_array_other(_ r: Recorder) {
    let t = NSArray(array: [str("v"), NSNull()]).description
    r.record("units", units(t))
}
