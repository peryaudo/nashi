// SPDX-License-Identifier: Apache-2.0
// `as` from NSDecimalNumber built from integers and parts (_unconditionallyBridgeFromObjectiveC).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_bridge_from_nsdecimalnumber_values(_ r: Recorder) {
    let a = NSDecimalNumber(value: 42) as Decimal
    let b = NSDecimalNumber(mantissa: 12345, exponent: -3, isNegative: true) as Decimal
    r.record("integer", a.description)
    r.record("parts", b.description)
}
