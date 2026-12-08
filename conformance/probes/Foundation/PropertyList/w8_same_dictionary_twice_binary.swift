// SPDX-License-Identifier: Apache-2.0
// W8: the same dictionary of five keys written twice as binary gives equal bytes.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_w8_same_dictionary_twice_binary(_ r: Recorder) {
    let v: [String: Any] = ["e": 5, "a": 1, "c": 3, "b": 2, "d": 4]
    let d1 = try? PropertyListSerialization.data(fromPropertyList: v, format: .binary, options: 0)
    let d2 = try? PropertyListSerialization.data(fromPropertyList: v, format: .binary, options: 0)
    r.record("both_ok", d1 != nil && d2 != nil)
    r.record("equal", d1 == d2)
}
