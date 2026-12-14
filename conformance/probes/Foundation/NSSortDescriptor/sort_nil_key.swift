// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_sort_nil_key(_ r: Recorder) {
    let values = NSArray(array: [3, 1, 2])
    let ordered = values.sortedArray(using: [NSSortDescriptor(key: nil, ascending: true)])
    r.record("order", ordered.map { ($0 as! NSNumber).intValue })
}
