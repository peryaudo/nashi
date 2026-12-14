// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_sort_precondition_single_missing_selector(_ r: Recorder) {
    let descriptor = NSSortDescriptor(key: "self", ascending: true, selector: NSSelectorFromString("noSuchCompare:"))
    let values = NSArray(object: "b" as NSString)
    r.record("order", values.sortedArray(using: [descriptor]).map { $0 as! String })
}
