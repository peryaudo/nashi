// SPDX-License-Identifier: Apache-2.0
// init?(rawValue:) of the calculation errors, inside and outside the domain (U12).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_calculationerror_init_rawValue(_ r: Recorder) {
    for raw in 0...7 {
        let e = NSDecimalNumber.CalculationError(rawValue: UInt(raw))
        r.record("raw\(raw)", e.map { Int($0.rawValue) })
    }
}
