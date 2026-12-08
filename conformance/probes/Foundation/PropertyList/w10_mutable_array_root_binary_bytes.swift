// SPDX-License-Identifier: Apache-2.0
// W10: a mutable array of mutable strings gives the same binary bytes as the immutable Swift equivalent (no dictionary keys, so no key order is involved).
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_w10_mutable_array_root_binary_bytes(_ r: Recorder) {
    let m = NSMutableArray(array: [NSMutableString(string: "a"), NSMutableString(string: "bc"), NSMutableString(string: "def")])
    let i: [Any] = ["a", "bc", "def"]
    let d1 = try? PropertyListSerialization.data(fromPropertyList: m, format: .binary, options: 0)
    let d2 = try? PropertyListSerialization.data(fromPropertyList: i, format: .binary, options: 0)
    r.record("both_ok", d1 != nil && d2 != nil)
    r.record("equal", d1 == d2)
}
