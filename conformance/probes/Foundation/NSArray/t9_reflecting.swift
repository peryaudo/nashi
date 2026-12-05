// SPDX-License-Identifier: Apache-2.0
// T9: String(reflecting:) against description.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// Whether an element is the very object given.
private func same(_ x: Any?, _ y: AnyObject) -> Bool { (x as AnyObject?) === y }

func probe_Foundation_NSArray_t9_reflecting(_ r: Recorder) {
    let a = strs(["a", "b"])
    r.record("same", String(reflecting: a) == a.description)
}
