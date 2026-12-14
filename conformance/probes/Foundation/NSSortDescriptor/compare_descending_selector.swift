// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compare_descending_selector(_ r: Recorder) {
    let descriptor = NSSortDescriptor(key: "self", ascending: false, selector: NSSelectorFromString("compare:"))
    r.record("comparison", descriptor.compare(NSNumber(value: 1), to: NSNumber(value: 2)).rawValue)
}
