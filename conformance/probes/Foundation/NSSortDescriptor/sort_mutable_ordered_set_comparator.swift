// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_sort_mutable_ordered_set_comparator(_ r: Recorder) {
    let values = NSMutableOrderedSet(array: [4, 2, 3])
    let descriptors: [NSSortDescriptor] = [NSSortDescriptor(key: "self", ascending: false, comparator: { ($0 as! NSNumber).compare($1 as! NSNumber) })]
    values.sort(using: descriptors)
    let ordered = (0..<values.count).map { (values.object(at: $0) as! NSNumber).intValue }
    r.record("order", ordered)
}
