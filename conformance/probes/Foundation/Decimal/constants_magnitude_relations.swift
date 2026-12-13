// SPDX-License-Identifier: Apache-2.0
// How the magnitude constants relate, with their exponents and significands.
import Foundation
import ProbeKit

private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_constants_magnitude_relations(_ r: Recorder) {
    r.record("least_is_negated_greatest", Decimal.leastFiniteMagnitude == 0 - Decimal.greatestFiniteMagnitude)
    r.record("normal_equals_nonzero", Decimal.leastNormalMagnitude == Decimal.leastNonzeroMagnitude)
    r.record("greatest", rep(Decimal.greatestFiniteMagnitude))
    r.record("normal", rep(Decimal.leastNormalMagnitude))
    r.record("nonzero", rep(Decimal.leastNonzeroMagnitude))
}
