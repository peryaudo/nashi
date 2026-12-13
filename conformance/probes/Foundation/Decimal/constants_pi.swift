// SPDX-License-Identifier: Apache-2.0
// The description and representation of pi (U20).
import Foundation
import ProbeKit

private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_constants_pi(_ r: Recorder) {
    r.record("pi", rep(Decimal.pi))
}
