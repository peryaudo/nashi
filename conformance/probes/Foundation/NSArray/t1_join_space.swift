// SPDX-License-Identifier: Apache-2.0
// T1: componentsJoined(by: " ") of here, be, dragons.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

func probe_Foundation_NSArray_t1_join_space(_ r: Recorder) {
    let s = strs(["here", "be", "dragons"]).componentsJoined(by: " ")
    r.record("text", s)
}
