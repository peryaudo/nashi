// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_sort_nested_dictionary_other(_ r: Recorder) {
    let first: NSDictionary = ["a": ["b": 7], "id": "first"]
    let second: NSDictionary = ["a": ["b": 5], "id": "second"]
    let values = NSArray(array: [first, second])
    let ordered = values.sortedArray(using: [NSSortDescriptor(key: "a.b", ascending: true)])
    r.record("order", ordered.map { ($0 as! NSDictionary)["id"] as! String })
}
