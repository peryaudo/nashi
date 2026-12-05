// SPDX-License-Identifier: Apache-2.0
// Q9: an NSDictionary whose key is an array, looked up with an equal array made separately.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_q9_dictionary_key(_ r: Recorder) {
    let key = strs(["a", "b"])
    let d = NSDictionary(object: "v", forKey: key)
    r.record("found", d.object(forKey: strs(["a", "b"])) != nil)
}
