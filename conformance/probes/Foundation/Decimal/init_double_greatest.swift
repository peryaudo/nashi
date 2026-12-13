// SPDX-License-Identifier: Apache-2.0
// init(_: Double) of the greatest finite Double, alone (U3).
import Foundation
import ProbeKit

private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_init_double_greatest(_ r: Recorder) {
    let greatest: Double = Double.greatestFiniteMagnitude
    r.record("greatest", rep(Decimal(greatest)))
}
