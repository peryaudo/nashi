// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a13_decimal_beside_string_double_1e20(_ r: Recorder) {
    let n = NSNumber(value: Double(1e20))
    let decimal = n.decimalValue.description
    let string = n.stringValue
    r.record("decimalValue", decimal)
    r.record("stringValue", string)
    r.record("equal", decimal == string)
}
