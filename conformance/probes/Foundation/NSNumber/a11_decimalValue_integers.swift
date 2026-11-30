// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a11_decimalValue_integers(_ r: Recorder) {
    r.record("int42", NSNumber(value: Int(42)).decimalValue.description)
    r.record("intMinus7", NSNumber(value: Int(-7)).decimalValue.description)
    r.record("boolTrue", NSNumber(value: true).decimalValue.description)
}
