// SPDX-License-Identifier: Apache-2.0
// T2: componentsJoined(by: ",") with the numbers -7, 0.5 and false bridged from Swift.
import Foundation
import ProbeKit

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

/// The UTF-16 code units of a string.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSArray_t2_join_numbers_other(_ r: Recorder) {
    let s = NSArray(array: [-7, 0.5, false] as [Any]).componentsJoined(by: ",")
    r.record("text", s)
    r.record("units", units(s))
}
