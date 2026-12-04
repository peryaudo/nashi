// SPDX-License-Identifier: Apache-2.0
// A2: whether the NSString keys "a" to "h" given in descending order give the same order of allKeys as ascending.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_a2_descending_same_order_strings(_ r: Recorder) {
    let names = ["a", "b", "c", "d", "e", "f", "g", "h"]
    let up = NSDictionary(objects: names.map { str($0) }, forKeys: names.map { str($0) })
    let down = NSDictionary(objects: names.reversed().map { str($0) }, forKeys: names.reversed().map { str($0) })
    r.record("same", up.allKeys.map { ($0 as? String) ?? "?" } == down.allKeys.map { ($0 as? String) ?? "?" })
}
