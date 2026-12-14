// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_sort_precondition_single_missing_key(_ r: Recorder) {
    let descriptor = NSSortDescriptor(key: "missing", ascending: true)
    let values = NSArray(object: NSObject())
    r.record("count", values.sortedArray(using: [descriptor]).count)
}
