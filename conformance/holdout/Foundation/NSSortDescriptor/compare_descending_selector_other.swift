// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compare_descending_selector_other(_ r: Recorder) {
    let descriptor = NSSortDescriptor(key: "self", ascending: false, selector: NSSelectorFromString("compare:"))
    r.record("comparison", descriptor.compare(NSNumber(value: 4), to: NSNumber(value: 9)).rawValue)
}
