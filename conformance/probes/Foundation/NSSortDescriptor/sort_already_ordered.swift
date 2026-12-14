// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_sort_already_ordered(_ r: Recorder) {
    let values = NSArray(array: [1, 2, 3])
    let ordered = values.sortedArray(using: [NSSortDescriptor(key: "self", ascending: true)])
    r.record("order", ordered.map { ($0 as! NSNumber).intValue })
}
