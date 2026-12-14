// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_sort_array_numbers(_ r: Recorder) {
    let values = NSArray(array: [3, 1, 2])
    let descriptors: [NSSortDescriptor] = [NSSortDescriptor(key: "self", ascending: true)]
    let ordered = values.sortedArray(using: descriptors).map { ($0 as! NSNumber).intValue }
    r.record("order", ordered)
}
