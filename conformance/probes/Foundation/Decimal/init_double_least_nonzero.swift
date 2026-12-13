// SPDX-License-Identifier: Apache-2.0
// init(_: Double) of the least nonzero Double (U3).
import Foundation
import ProbeKit

private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_init_double_least_nonzero(_ r: Recorder) {
    let least: Double = Double.leastNonzeroMagnitude
    r.record("least", rep(Decimal(least)))
}
