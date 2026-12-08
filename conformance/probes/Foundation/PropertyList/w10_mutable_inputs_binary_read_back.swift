// SPDX-License-Identifier: Apache-2.0
// W10: a mutable dictionary of mutable array, string and data gives binary data that reads back equal to that of the immutable Swift equivalent (key order of binary output is not fixed, so bytes are not compared).
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_w10_mutable_inputs_binary_read_back(_ r: Recorder) {
    let m = NSMutableDictionary()
    m.setObject(NSMutableArray(array: ["x", "y"]), forKey: "a" as NSString)
    m.setObject(NSMutableString(string: "text"), forKey: "s" as NSString)
    m.setObject(NSMutableData(bytes: [UInt8(1), 2], length: 2), forKey: "x" as NSString)
    let i: [String: Any] = ["a": ["x", "y"], "s": "text", "x": Data([1, 2])]
    let d1 = try? PropertyListSerialization.data(fromPropertyList: m, format: .binary, options: 0)
    let d2 = try? PropertyListSerialization.data(fromPropertyList: i, format: .binary, options: 0)
    r.record("both_ok", d1 != nil && d2 != nil)
    r.record("lengths_equal", d1?.count == d2?.count)
    let b1 = d1.flatMap { try? PropertyListSerialization.propertyList(from: $0, options: [], format: nil) } as? NSDictionary
    let b2 = d2.flatMap { try? PropertyListSerialization.propertyList(from: $0, options: [], format: nil) } as? NSDictionary
    r.record("read_back_equal", b1 != nil && b1 == b2)
    r.record("keys", (b1?.allKeys as? [String])?.sorted())
    r.record("a", b1?["a"] as? [String])
    r.record("s", b1?["s"] as? String)
    r.record("x", (b1?["x"] as? Data).map { Array($0) })
}
