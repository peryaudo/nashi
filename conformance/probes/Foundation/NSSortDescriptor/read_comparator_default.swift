// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_read_comparator_default(_ r: Recorder) {
    let descriptor = NSSortDescriptor(key: "age", ascending: true)
    r.record("comparison", descriptor.comparator(NSNumber(value: 1), NSNumber(value: 2)).rawValue)
}
