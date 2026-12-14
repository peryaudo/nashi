// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_sort_array_preserves_receiver(_ r: Recorder) {
    let values = NSArray(array: [3, 1, 2])
    let ordered = values.sortedArray(using: [NSSortDescriptor(key: "self", ascending: true)])
    r.record("receiver", values.map { ($0 as! NSNumber).intValue })
}
