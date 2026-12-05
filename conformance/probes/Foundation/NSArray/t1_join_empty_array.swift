// SPDX-License-Identifier: Apache-2.0
// T1: componentsJoined(by:) of an empty array.
import Foundation
import ProbeKit

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

func probe_Foundation_NSArray_t1_join_empty_array(_ r: Recorder) {
    let s = NSArray().componentsJoined(by: " ")
    r.record("text", s)
}
