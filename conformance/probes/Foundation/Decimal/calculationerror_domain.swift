// SPDX-License-Identifier: Apache-2.0
// rawValue and description of every calculation error (U12).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_calculationerror_domain(_ r: Recorder) {
    let errors: [(String, NSDecimalNumber.CalculationError)] = [
        ("noError", .noError), ("lossOfPrecision", .lossOfPrecision), ("overflow", .overflow),
        ("underflow", .underflow), ("divideByZero", .divideByZero),
    ]
    for (label, e) in errors {
        r.record(label + "_raw", Int(e.rawValue))
        r.record(label + "_description", String(describing: e))
    }
}
