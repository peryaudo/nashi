// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_sort_mixed_classes_comparator(_ r: Recorder) {
    let descriptor = NSSortDescriptor(key: "self", ascending: true, comparator: {
        let first = ($0 as! NSObject).description
        let second = ($1 as! NSObject).description
        return first.compare(second, options: .literal)
    })
    let values = NSArray(array: [NSNumber(value: 2), "1" as NSString])
    r.record("order", values.sortedArray(using: [descriptor]).map { ($0 as! NSObject).description })
}
