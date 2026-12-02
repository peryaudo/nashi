// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a13_decimal_beside_string_bool_true(_ r: Recorder) {
    let n = NSNumber(value: true)
    let decimal = n.decimalValue.description
    let string = n.stringValue
    r.record("decimalValue", decimal)
    r.record("stringValue", string)
    r.record("equal", decimal == string)
}
