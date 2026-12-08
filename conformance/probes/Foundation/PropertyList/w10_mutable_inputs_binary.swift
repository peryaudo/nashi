// SPDX-License-Identifier: Apache-2.0
// W10: a mutable dictionary of mutable array, string and data gives the same binary bytes as the immutable Swift equivalent.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_w10_mutable_inputs_binary(_ r: Recorder) {
    let m = NSMutableDictionary()
    m.setObject(NSMutableArray(array: ["x", "y"]), forKey: "a" as NSString)
    m.setObject(NSMutableString(string: "text"), forKey: "s" as NSString)
    m.setObject(NSMutableData(bytes: [UInt8(1), 2], length: 2), forKey: "x" as NSString)
    let i: [String: Any] = ["a": ["x", "y"], "s": "text", "x": Data([1, 2])]
    let d1 = try? PropertyListSerialization.data(fromPropertyList: m, format: .binary, options: 0)
    let d2 = try? PropertyListSerialization.data(fromPropertyList: i, format: .binary, options: 0)
    r.record("both_ok", d1 != nil && d2 != nil)
    r.record("equal", d1 == d2)
}
