// SPDX-License-Identifier: Apache-2.0
// W8: two dictionaries with the same entries inserted in opposite orders, written as binary: equal bytes or not.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_w8_insertion_order_binary(_ r: Recorder) {
    let m1 = NSMutableDictionary()
    let m2 = NSMutableDictionary()
    let keys = ["p", "q", "r", "s", "t"]
    for k in keys { m1.setObject(k.uppercased(), forKey: k as NSString) }
    for k in keys.reversed() { m2.setObject(k.uppercased(), forKey: k as NSString) }
    let d1 = try? PropertyListSerialization.data(fromPropertyList: m1, format: .binary, options: 0)
    let d2 = try? PropertyListSerialization.data(fromPropertyList: m2, format: .binary, options: 0)
    r.record("both_ok", d1 != nil && d2 != nil)
    r.record("equal", d1 == d2)
}
