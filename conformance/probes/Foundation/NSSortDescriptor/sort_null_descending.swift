// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_sort_null_descending(_ r: Recorder) {
    let a: NSDictionary = ["id": "has", "nick": "z"]
    let b: NSDictionary = ["id": "null", "nick": NSNull()]
    let values = NSArray(array: [a, b])
    let ordered = values.sortedArray(using: [NSSortDescriptor(key: "nick", ascending: false)])
    r.record("order", ordered.map { ($0 as! NSDictionary)["id"] as! String })
}
