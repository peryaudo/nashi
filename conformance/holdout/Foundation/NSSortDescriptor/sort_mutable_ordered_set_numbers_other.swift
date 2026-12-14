// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_sort_mutable_ordered_set_numbers_other(_ r: Recorder) {
    let values = NSMutableOrderedSet(array: [8, 9, 4, 6])
    let descriptors: [NSSortDescriptor] = [NSSortDescriptor(key: "self", ascending: true)]
    values.sort(using: descriptors)
    let ordered = (0..<values.count).map { (values.object(at: $0) as! NSNumber).intValue }
    r.record("order", ordered)
}
