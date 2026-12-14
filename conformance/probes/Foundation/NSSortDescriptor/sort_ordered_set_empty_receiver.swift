// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_sort_ordered_set_empty_receiver(_ r: Recorder) {
    let values = NSOrderedSet(array: [])
    let descriptors: [NSSortDescriptor] = [NSSortDescriptor(key: "self", ascending: false)]
    let ordered = values.sortedArray(using: descriptors).map { ($0 as! NSNumber).intValue }
    r.record("order", ordered)
}
