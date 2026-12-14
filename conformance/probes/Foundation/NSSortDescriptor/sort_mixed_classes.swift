// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_sort_mixed_classes(_ r: Recorder) {
    let values = NSArray(array: [NSNumber(value: 2), "1" as NSString])
    let ordered = values.sortedArray(using: [NSSortDescriptor(key: "self", ascending: true)])
    r.record("order", ordered.map { $0 is NSNumber ? "number" : "string" })
}
