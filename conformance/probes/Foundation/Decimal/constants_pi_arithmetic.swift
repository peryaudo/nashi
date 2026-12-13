// SPDX-License-Identifier: Apache-2.0
// Arithmetic with pi.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_constants_pi_arithmetic(_ r: Recorder) {
    r.record("twice", (Decimal.pi * 2).description)
    r.record("square", (Decimal.pi * Decimal.pi).description)
    r.record("above_double", Decimal.pi == Decimal(Double.pi))
}
