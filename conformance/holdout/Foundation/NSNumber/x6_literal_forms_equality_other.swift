// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_x6_literal_forms_equality_other(_ r: Recorder) {
    let zero: NSNumber = 0
    let zeroDouble: NSNumber = 0.0
    let no: NSNumber = false
    r.record("literalVsInt", zero == NSNumber(value: Int(0)))
    r.record("doubleVsInt", zeroDouble == zero)
    r.record("falseVsZero", no == zero)
}
