// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a11_decimalValue_integers_other(_ r: Recorder) {
    r.record("int1000", NSNumber(value: Int(1000)).decimalValue.description)
    r.record("intMinus1", NSNumber(value: Int(-1)).decimalValue.description)
    r.record("boolFalse", NSNumber(value: false).decimalValue.description)
}
