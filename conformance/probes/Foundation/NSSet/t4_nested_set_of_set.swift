// SPDX-License-Identifier: Apache-2.0
// T4: description of a set whose one member is NSSet(array: [sset(["a"])]): code units.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

/// The UTF-16 code units of a text.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSSet_t4_nested_set_of_set(_ r: Recorder) {
    let d = NSSet(array: [NSSet(array: [sset(["a"])])]).description
    r.record("units", units(d))
}
