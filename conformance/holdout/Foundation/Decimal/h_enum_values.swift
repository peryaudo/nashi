// SPDX-License-Identifier: Apache-2.0
// The enumerations built from raw values.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_h_enum_values(_ r: Recorder) {
    let modes = [3, 1, 4, 9].map { NSDecimalNumber.RoundingMode(rawValue: UInt($0)).map { String(describing: $0) } }
    r.record("modes", modes)
    let errors = [4, 2, 5, 100].map { NSDecimalNumber.CalculationError(rawValue: UInt($0)).map { String(describing: $0) } }
    r.record("errors", errors)
    let mode: Decimal.RoundingMode? = .init(rawValue: 2)
    r.record("is_up", mode == .up)
    let error: Decimal.CalculationError? = .init(rawValue: 3)
    r.record("is_underflow", error == .underflow)
    r.record("types_match", String(describing: type(of: mode)) == String(describing: NSDecimalNumber.RoundingMode?.self))
}
