// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_sort_set_numbers_other(_ r: Recorder) {
    let values = NSSet(array: [8, 9, 4, 6])
    let descriptors: [NSSortDescriptor] = [NSSortDescriptor(key: "self", ascending: true)]
    let ordered = values.sortedArray(using: descriptors).map { ($0 as! NSNumber).intValue }
    r.record("order", ordered)
}
