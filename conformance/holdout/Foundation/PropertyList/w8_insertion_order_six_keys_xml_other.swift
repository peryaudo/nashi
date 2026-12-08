// SPDX-License-Identifier: Apache-2.0
// W8: two dictionaries with six entries inserted in opposite orders, written as xml: equal bytes or not.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_w8_insertion_order_six_keys_xml_other(_ r: Recorder) {
    let m1 = NSMutableDictionary()
    let m2 = NSMutableDictionary()
    let keys = ["zz", "y", "x1", "w", "v", "u0"]
    for k in keys { m1.setObject(k, forKey: k as NSString) }
    for k in keys.reversed() { m2.setObject(k, forKey: k as NSString) }
    let d1 = try? PropertyListSerialization.data(fromPropertyList: m1, format: .xml, options: 0)
    let d2 = try? PropertyListSerialization.data(fromPropertyList: m2, format: .xml, options: 0)
    r.record("both_ok", d1 != nil && d2 != nil)
    r.record("equal", d1 == d2)
}
