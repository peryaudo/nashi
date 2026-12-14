// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compare_descending_comparator(_ r: Recorder) {
    let descriptor = NSSortDescriptor(key: "self", ascending: false, comparator: { ($0 as! NSNumber).compare($1 as! NSNumber) })
    r.record("comparison", descriptor.compare(NSNumber(value: 1), to: NSNumber(value: 2)).rawValue)
}
