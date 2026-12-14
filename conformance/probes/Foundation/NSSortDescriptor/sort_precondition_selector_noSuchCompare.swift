// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_sort_precondition_selector_noSuchCompare(_ r: Recorder) {
    let values = NSArray(array: ["b", "a"])
    let ordered = values.sortedArray(using: [NSSortDescriptor(key: "self", ascending: true, selector: NSSelectorFromString("noSuchCompare:"))])
    r.record("order", ordered.map { $0 as! String })
}
