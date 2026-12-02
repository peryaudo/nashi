// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a13_decimal_beside_string_int_minus300(_ r: Recorder) {
    let n = NSNumber(value: Int(-300))
    let decimal = n.decimalValue.description
    let string = n.stringValue
    r.record("decimalValue", decimal)
    r.record("stringValue", string)
    r.record("equal", decimal == string)
}
