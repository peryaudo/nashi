// SPDX-License-Identifier: Apache-2.0
// The constants in arithmetic.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_h_constants_use(_ r: Recorder) {
    r.record("pi_minus_three", (Decimal.pi - 3).description)
    r.record("greatest_halved", (Decimal.greatestFiniteMagnitude / 2).description)
    r.record("least_sum", (Decimal.leastFiniteMagnitude + Decimal.greatestFiniteMagnitude).description)
    r.record("nonzero_positive", Decimal.leastNonzeroMagnitude > 0)
    r.record("normal_positive", Decimal.leastNormalMagnitude > 0)
    r.record("nan_sum", (Decimal.quietNaN + Decimal.nan).isNaN)
    r.record("radix_cubed", pow(Decimal(Decimal.radix), 3).description)
}
