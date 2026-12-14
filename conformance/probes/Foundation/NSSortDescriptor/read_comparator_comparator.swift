// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_read_comparator_comparator(_ r: Recorder) {
    let descriptor = NSSortDescriptor(key: "self", ascending: false, comparator: { ($0 as! NSNumber).compare($1 as! NSNumber) })
    r.record("comparison", descriptor.comparator(NSNumber(value: 1), NSNumber(value: 2)).rawValue)
}
