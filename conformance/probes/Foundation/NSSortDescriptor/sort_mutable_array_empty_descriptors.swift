// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_sort_mutable_array_empty_descriptors(_ r: Recorder) {
    let values = NSMutableArray(array: [3, 1, 2])
    let descriptors: [NSSortDescriptor] = []
    values.sort(using: descriptors)
    let ordered = (0..<values.count).map { (values.object(at: $0) as! NSNumber).intValue }
    r.record("order", ordered)
}
