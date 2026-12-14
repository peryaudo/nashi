// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_sort_set_empty_descriptors(_ r: Recorder) {
    let values = NSSet(array: [3, 1, 2])
    let descriptors: [NSSortDescriptor] = []
    let before = values.allObjects.map { ($0 as! NSNumber).intValue }
    let ordered = values.sortedArray(using: descriptors).map { ($0 as! NSNumber).intValue }
    r.record("matches_all_objects", ordered == before)
}
